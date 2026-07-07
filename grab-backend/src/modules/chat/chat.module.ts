import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ChatController } from './chat.controller';
import { ChatService } from './chat.service';
import { Conversation } from '../../database/entities/conversation.entity';
import { ChatMessage } from '../../database/entities/chat-message.entity';

@Module({
  imports: [TypeOrmModule.forFeature([Conversation, ChatMessage])],
  controllers: [ChatController],
  providers: [ChatService],
  exports: [ChatService],
})
export class ChatModule {}
