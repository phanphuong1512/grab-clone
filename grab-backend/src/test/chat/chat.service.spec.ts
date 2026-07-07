import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException, ForbiddenException } from '@nestjs/common';
import { ChatService } from '../../modules/chat/chat.service';
import { Conversation, ConversationType } from '../../database/entities/conversation.entity';
import { ChatMessage, ChatMessageType } from '../../database/entities/chat-message.entity';

describe('ChatService', () => {
  let service: ChatService;
  let conversationRepository: {
    create: jest.Mock;
    save: jest.Mock;
    findOne: jest.Mock;
    createQueryBuilder: jest.Mock;
  };
  let chatMessageRepository: {
    create: jest.Mock;
    save: jest.Mock;
    findAndCount: jest.Mock;
    createQueryBuilder: jest.Mock;
  };

  const mockConvQueryBuilder = {
    where: jest.fn().mockReturnThis(),
    orderBy: jest.fn().mockReturnThis(),
    getMany: jest.fn(),
  };

  const mockMsgQueryBuilder = {
    update: jest.fn().mockReturnThis(),
    set: jest.fn().mockReturnThis(),
    where: jest.fn().mockReturnThis(),
    andWhere: jest.fn().mockReturnThis(),
    execute: jest.fn(),
  };

  beforeEach(async () => {
    conversationRepository = {
      create: jest.fn(),
      save: jest.fn(),
      findOne: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(mockConvQueryBuilder),
    };

    chatMessageRepository = {
      create: jest.fn(),
      save: jest.fn(),
      findAndCount: jest.fn(),
      createQueryBuilder: jest.fn().mockReturnValue(mockMsgQueryBuilder),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        ChatService,
        { provide: getRepositoryToken(Conversation), useValue: conversationRepository },
        { provide: getRepositoryToken(ChatMessage), useValue: chatMessageRepository },
      ],
    }).compile();

    service = module.get<ChatService>(ChatService);
  });

  describe('createConversation', () => {
    it('should create a conversation with participants', async () => {
      const conversation = { id: '1', type: ConversationType.CUSTOMER_DRIVER };
      conversationRepository.create.mockReturnValue(conversation);
      conversationRepository.save.mockResolvedValue(conversation);

      const result = await service.createConversation(
        ConversationType.CUSTOMER_DRIVER,
        ['user1', 'user2'],
      );

      expect(result).toEqual(conversation);
      expect(conversationRepository.create).toHaveBeenCalledWith({
        type: ConversationType.CUSTOMER_DRIVER,
        participants: [
          { userId: 'user1', role: 'customer' },
          { userId: 'user2', role: 'provider' },
        ],
      });
    });
  });

  describe('getConversations', () => {
    it('should return conversations for user', async () => {
      const conversations = [
        { id: '1', participants: [{ userId: 'user1', role: 'customer' }] },
      ];
      mockConvQueryBuilder.getMany.mockResolvedValue(conversations);

      const result = await service.getConversations('user1');

      expect(result).toEqual(conversations);
    });
  });

  describe('getMessages', () => {
    it('should return messages for a conversation', async () => {
      const conversation = {
        id: '1',
        participants: [{ userId: 'user1', role: 'customer' }],
      };
      conversationRepository.findOne.mockResolvedValue(conversation);
      chatMessageRepository.findAndCount.mockResolvedValue([[{ id: '1', content: 'hi' }], 1]);

      const result = await service.getMessages('1', 'user1', { page: 1, limit: 20 });

      expect(result.data).toHaveLength(1);
      expect(result.total).toBe(1);
    });

    it('should throw NotFoundException for non-existent conversation', async () => {
      conversationRepository.findOne.mockResolvedValue(null);

      await expect(
        service.getMessages('1', 'user1', { page: 1, limit: 20 }),
      ).rejects.toThrow(NotFoundException);
    });

    it('should throw ForbiddenException for non-participant', async () => {
      const conversation = {
        id: '1',
        participants: [{ userId: 'user2', role: 'driver' }],
      };
      conversationRepository.findOne.mockResolvedValue(conversation);

      await expect(
        service.getMessages('1', 'user1', { page: 1, limit: 20 }),
      ).rejects.toThrow(ForbiddenException);
    });
  });

  describe('sendMessage', () => {
    it('should send a message and update conversation', async () => {
      const conversation = {
        id: '1',
        participants: [{ userId: 'user1', role: 'customer' }],
        lastMessage: null,
        lastMessageAt: null,
      };
      const message = { id: '1', conversationId: '1', senderId: 'user1', content: 'hello' };

      conversationRepository.findOne.mockResolvedValue(conversation);
      chatMessageRepository.create.mockReturnValue(message);
      chatMessageRepository.save.mockResolvedValue(message);
      conversationRepository.save.mockResolvedValue({ ...conversation, lastMessage: 'hello' });

      const result = await service.sendMessage('1', 'user1', 'hello');

      expect(result).toEqual(message);
    });

    it('should throw NotFoundException for non-existent conversation', async () => {
      conversationRepository.findOne.mockResolvedValue(null);

      await expect(
        service.sendMessage('1', 'user1', 'hello'),
      ).rejects.toThrow(NotFoundException);
    });
  });

  describe('markAsRead', () => {
    it('should mark unread messages as read', async () => {
      const conversation = {
        id: '1',
        participants: [{ userId: 'user1', role: 'customer' }],
      };
      conversationRepository.findOne.mockResolvedValue(conversation);

      await service.markAsRead('1', 'user1');

      expect(mockMsgQueryBuilder.execute).toHaveBeenCalled();
    });

    it('should throw NotFoundException for non-existent conversation', async () => {
      conversationRepository.findOne.mockResolvedValue(null);

      await expect(service.markAsRead('1', 'user1')).rejects.toThrow(NotFoundException);
    });
  });
});
