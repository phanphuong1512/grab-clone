import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Conversation, ConversationType } from '../../database/entities/conversation.entity';
import { ChatMessage, ChatMessageType } from '../../database/entities/chat-message.entity';
import { PaginationDto } from '../../common/dto/pagination.dto';

@Injectable()
export class ChatService {
  constructor(
    @InjectRepository(Conversation)
    private readonly conversationRepository: Repository<Conversation>,
    @InjectRepository(ChatMessage)
    private readonly chatMessageRepository: Repository<ChatMessage>,
  ) {}

  async createConversation(
    type: ConversationType,
    participantIds: string[],
  ): Promise<Conversation> {
    const participants = participantIds.map((userId, index) => ({
      userId,
      role: index === 0 ? 'customer' : 'provider',
    }));

    const conversation = this.conversationRepository.create({
      type,
      participants,
    });

    return this.conversationRepository.save(conversation);
  }

  async getConversations(userId: string): Promise<Conversation[]> {
    const conversations = await this.conversationRepository
      .createQueryBuilder('conversation')
      .where('conversation.participants @> :participant', {
        participant: JSON.stringify([{ userId }]),
      })
      .orderBy('conversation.lastMessageAt', 'DESC')
      .getMany();

    return conversations.filter((conv) =>
      conv.participants.some((p) => p.userId === userId),
    );
  }

  async getMessages(
    conversationId: string,
    userId: string,
    pagination: PaginationDto,
  ): Promise<{ data: ChatMessage[]; total: number }> {
    const conversation = await this.conversationRepository.findOne({
      where: { id: conversationId },
    });

    if (!conversation) {
      throw new NotFoundException('Conversation not found');
    }

    const isParticipant = conversation.participants.some((p) => p.userId === userId);
    if (!isParticipant) {
      throw new ForbiddenException('You are not a participant in this conversation');
    }

    const { page = 1, limit = 20 } = pagination;

    const [data, total] = await this.chatMessageRepository.findAndCount({
      where: { conversationId },
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return { data, total };
  }

  async sendMessage(
    conversationId: string,
    senderId: string,
    content: string,
    type: ChatMessageType = ChatMessageType.TEXT,
  ): Promise<ChatMessage> {
    const conversation = await this.conversationRepository.findOne({
      where: { id: conversationId },
    });

    if (!conversation) {
      throw new NotFoundException('Conversation not found');
    }

    const isParticipant = conversation.participants.some((p) => p.userId === senderId);
    if (!isParticipant) {
      throw new ForbiddenException('You are not a participant in this conversation');
    }

    const message = this.chatMessageRepository.create({
      conversationId,
      senderId,
      content,
      type,
    });

    const savedMessage = await this.chatMessageRepository.save(message);

    const updatedConversation = {
      ...conversation,
      lastMessageAt: new Date(),
      lastMessage: content,
    };
    await this.conversationRepository.save(updatedConversation);

    return savedMessage;
  }

  async markAsRead(conversationId: string, userId: string): Promise<void> {
    const conversation = await this.conversationRepository.findOne({
      where: { id: conversationId },
    });

    if (!conversation) {
      throw new NotFoundException('Conversation not found');
    }

    await this.chatMessageRepository
      .createQueryBuilder()
      .update(ChatMessage)
      .set({ isRead: true, readAt: new Date() })
      .where('conversationId = :conversationId', { conversationId })
      .andWhere('senderId != :userId', { userId })
      .andWhere('isRead = :isRead', { isRead: false })
      .execute();
  }
}
