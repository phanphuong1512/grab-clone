import { Test, TestingModule } from '@nestjs/testing';
import { getRepositoryToken } from '@nestjs/typeorm';
import { NotFoundException } from '@nestjs/common';
import { MenuService } from './menu.service';
import { Menu } from '../../database/entities/menu.entity';
import { MenuCategory } from '../../database/entities/menu-category.entity';
import { MenuItem } from '../../database/entities/menu-item.entity';
import { MenuItemVariant } from '../../database/entities/menu-item-variant.entity';

describe('MenuService', () => {
  let service: MenuService;
  let menuRepository: { findOne: jest.Mock };
  let categoryRepository: { find: jest.Mock; findOne: jest.Mock; create: jest.Mock; save: jest.Mock; remove: jest.Mock };
  let itemRepository: { find: jest.Mock; findOne: jest.Mock; create: jest.Mock; save: jest.Mock; remove: jest.Mock };
  let variantRepository: { find: jest.Mock; findOne: jest.Mock; create: jest.Mock; save: jest.Mock; remove: jest.Mock };

  const mockMenu = { id: 'menu-1', merchantId: 'merchant-1', name: 'Main Menu', isActive: true };
  const mockCategory = { id: 'cat-1', menuId: 'menu-1', name: 'Appetizers', sortOrder: 0 };
  const mockItem = { id: 'item-1', categoryId: 'cat-1', name: 'Spring Rolls', price: 8.99, isAvailable: true };
  const mockVariant = { id: 'var-1', itemId: 'item-1', groupName: 'Size', name: 'Large', priceModifier: 2.00, isAvailable: true };

  beforeEach(async () => {
    menuRepository = { findOne: jest.fn() };
    categoryRepository = {
      find: jest.fn(),
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      remove: jest.fn(),
    };
    itemRepository = {
      find: jest.fn(),
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      remove: jest.fn(),
    };
    variantRepository = {
      find: jest.fn(),
      findOne: jest.fn(),
      create: jest.fn(),
      save: jest.fn(),
      remove: jest.fn(),
    };

    const module: TestingModule = await Test.createTestingModule({
      providers: [
        MenuService,
        { provide: getRepositoryToken(Menu), useValue: menuRepository },
        { provide: getRepositoryToken(MenuCategory), useValue: categoryRepository },
        { provide: getRepositoryToken(MenuItem), useValue: itemRepository },
        { provide: getRepositoryToken(MenuItemVariant), useValue: variantRepository },
      ],
    }).compile();

    service = module.get<MenuService>(MenuService);
  });

  describe('getMenu', () => {
    it('should return full menu with categories, items, and variants', async () => {
      menuRepository.findOne.mockResolvedValue(mockMenu);
      categoryRepository.find.mockResolvedValue([mockCategory]);
      itemRepository.find.mockResolvedValue([mockItem]);
      variantRepository.find.mockResolvedValue([mockVariant]);

      const result = await service.getMenu('merchant-1');

      expect(result.id).toBe('menu-1');
      expect(result.categories).toHaveLength(1);
      expect(result.categories[0].items).toHaveLength(1);
      expect(result.categories[0].items[0].variants).toHaveLength(1);
    });

    it('should throw NotFoundException when menu not found', async () => {
      menuRepository.findOne.mockResolvedValue(null);

      await expect(service.getMenu('nonexistent')).rejects.toThrow(NotFoundException);
    });
  });

  describe('createCategory', () => {
    it('should create a new menu category', async () => {
      menuRepository.findOne.mockResolvedValue(mockMenu);
      categoryRepository.create.mockReturnValue(mockCategory);
      categoryRepository.save.mockResolvedValue(mockCategory);

      const result = await service.createCategory('merchant-1', { name: 'Appetizers' });

      expect(result).toEqual(mockCategory);
      expect(categoryRepository.create).toHaveBeenCalledWith({
        menuId: 'menu-1',
        name: 'Appetizers',
        sortOrder: 0,
      });
    });

    it('should throw NotFoundException when menu not found', async () => {
      menuRepository.findOne.mockResolvedValue(null);

      await expect(service.createCategory('nonexistent', { name: 'Test' })).rejects.toThrow(
        NotFoundException,
      );
    });
  });

  describe('updateCategory', () => {
    it('should update an existing category', async () => {
      categoryRepository.findOne.mockResolvedValue(mockCategory);
      categoryRepository.save.mockResolvedValue({ ...mockCategory, name: 'Updated' });

      const result = await service.updateCategory('cat-1', { name: 'Updated' });

      expect(result.name).toBe('Updated');
    });

    it('should throw NotFoundException when category not found', async () => {
      categoryRepository.findOne.mockResolvedValue(null);

      await expect(service.updateCategory('nonexistent', {})).rejects.toThrow(NotFoundException);
    });
  });

  describe('deleteCategory', () => {
    it('should delete an existing category', async () => {
      categoryRepository.findOne.mockResolvedValue(mockCategory);
      categoryRepository.remove.mockResolvedValue(undefined);

      await service.deleteCategory('cat-1');

      expect(categoryRepository.remove).toHaveBeenCalledWith(mockCategory);
    });
  });

  describe('createItem', () => {
    it('should create a new menu item', async () => {
      categoryRepository.findOne.mockResolvedValue(mockCategory);
      itemRepository.create.mockReturnValue(mockItem);
      itemRepository.save.mockResolvedValue(mockItem);

      const result = await service.createItem('cat-1', {
        name: 'Spring Rolls',
        price: 8.99,
      });

      expect(result).toEqual(mockItem);
    });
  });

  describe('updateItem', () => {
    it('should update an existing item', async () => {
      itemRepository.findOne.mockResolvedValue(mockItem);
      itemRepository.save.mockResolvedValue({ ...mockItem, price: 9.99 });

      const result = await service.updateItem('item-1', { price: 9.99 });

      expect(result.price).toBe(9.99);
    });

    it('should throw NotFoundException when item not found', async () => {
      itemRepository.findOne.mockResolvedValue(null);

      await expect(service.updateItem('nonexistent', {})).rejects.toThrow(NotFoundException);
    });
  });

  describe('deleteItem', () => {
    it('should delete an existing item', async () => {
      itemRepository.findOne.mockResolvedValue(mockItem);
      itemRepository.remove.mockResolvedValue(undefined);

      await service.deleteItem('item-1');

      expect(itemRepository.remove).toHaveBeenCalledWith(mockItem);
    });
  });

  describe('createVariant', () => {
    it('should create a new variant for an item', async () => {
      itemRepository.findOne.mockResolvedValue(mockItem);
      variantRepository.create.mockReturnValue(mockVariant);
      variantRepository.save.mockResolvedValue(mockVariant);

      const result = await service.createVariant('item-1', {
        groupName: 'Size',
        name: 'Large',
        priceModifier: 2.00,
      });

      expect(result).toEqual(mockVariant);
    });
  });

  describe('updateVariant', () => {
    it('should update an existing variant', async () => {
      variantRepository.findOne.mockResolvedValue(mockVariant);
      variantRepository.save.mockResolvedValue({ ...mockVariant, name: 'Extra Large' });

      const result = await service.updateVariant('var-1', { name: 'Extra Large' });

      expect(result.name).toBe('Extra Large');
    });

    it('should throw NotFoundException when variant not found', async () => {
      variantRepository.findOne.mockResolvedValue(null);

      await expect(service.updateVariant('nonexistent', {})).rejects.toThrow(NotFoundException);
    });
  });

  describe('toggleAvailability', () => {
    it('should toggle item availability from true to false', async () => {
      itemRepository.findOne.mockResolvedValue(mockItem);
      itemRepository.save.mockResolvedValue({ ...mockItem, isAvailable: false });

      const result = await service.toggleAvailability('item-1');

      expect(result.isAvailable).toBe(false);
    });

    it('should toggle item availability from false to true', async () => {
      const unavailableItem = { ...mockItem, isAvailable: false };
      itemRepository.findOne.mockResolvedValue(unavailableItem);
      itemRepository.save.mockResolvedValue({ ...unavailableItem, isAvailable: true });

      const result = await service.toggleAvailability('item-1');

      expect(result.isAvailable).toBe(true);
    });
  });
});
