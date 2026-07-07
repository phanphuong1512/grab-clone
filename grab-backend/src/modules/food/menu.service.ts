import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Menu } from '../../database/entities/menu.entity';
import { MenuCategory } from '../../database/entities/menu-category.entity';
import { MenuItem } from '../../database/entities/menu-item.entity';
import { MenuItemVariant } from '../../database/entities/menu-item-variant.entity';
import { CreateMenuCategoryDto } from './dto/create-menu-category.dto';
import { CreateMenuItemDto } from './dto/create-menu-item.dto';
import { CreateMenuItemVariantDto } from './dto/create-menu-item-variant.dto';

@Injectable()
export class MenuService {
  constructor(
    @InjectRepository(Menu)
    private readonly menuRepository: Repository<Menu>,
    @InjectRepository(MenuCategory)
    private readonly categoryRepository: Repository<MenuCategory>,
    @InjectRepository(MenuItem)
    private readonly itemRepository: Repository<MenuItem>,
    @InjectRepository(MenuItemVariant)
    private readonly variantRepository: Repository<MenuItemVariant>,
  ) {}

  async getMenu(merchantId: string): Promise<Menu & { categories: (MenuCategory & { items: (MenuItem & { variants: MenuItemVariant[] })[] })[] }> {
    const menu = await this.menuRepository.findOne({
      where: { merchantId, isActive: true },
    });

    if (!menu) {
      throw new NotFoundException('Menu not found for this merchant');
    }

    const categories = await this.categoryRepository.find({
      where: { menuId: menu.id },
      order: { sortOrder: 'ASC' },
    });

    const categoriesWithItems = await Promise.all(
      categories.map(async (category) => {
        const items = await this.itemRepository.find({
          where: { categoryId: category.id },
          order: { sortOrder: 'ASC' },
        });

        const itemsWithVariants = await Promise.all(
          items.map(async (item) => {
            const variants = await this.variantRepository.find({
              where: { itemId: item.id },
              order: { sortOrder: 'ASC' },
            });
            return { ...item, variants };
          }),
        );

        return { ...category, items: itemsWithVariants };
      }),
    );

    return { ...menu, categories: categoriesWithItems } as Menu & {
      categories: (MenuCategory & { items: (MenuItem & { variants: MenuItemVariant[] })[] })[];
    };
  }

  async createCategory(merchantId: string, dto: CreateMenuCategoryDto): Promise<MenuCategory> {
    const menu = await this.findMenuByMerchant(merchantId);

    const category = this.categoryRepository.create({
      menuId: menu.id,
      name: dto.name,
      sortOrder: dto.sortOrder ?? 0,
    });

    return this.categoryRepository.save(category);
  }

  async updateCategory(categoryId: string, dto: Partial<CreateMenuCategoryDto>): Promise<MenuCategory> {
    const category = await this.findCategoryById(categoryId);

    const updated = { ...category, ...dto };
    return this.categoryRepository.save(updated);
  }

  async deleteCategory(categoryId: string): Promise<void> {
    const category = await this.findCategoryById(categoryId);
    await this.categoryRepository.remove(category);
  }

  async createItem(categoryId: string, dto: CreateMenuItemDto): Promise<MenuItem> {
    const category = await this.findCategoryById(categoryId);

    const item = this.itemRepository.create({
      categoryId: category.id,
      name: dto.name,
      description: dto.description,
      price: dto.price,
      imageUrl: dto.imageUrl,
      isAvailable: dto.isAvailable ?? true,
      preparationTimeMin: dto.preparationTimeMin,
      dietaryTags: dto.dietaryTags,
      sortOrder: dto.sortOrder ?? 0,
    });

    return this.itemRepository.save(item);
  }

  async updateItem(itemId: string, dto: Partial<CreateMenuItemDto>): Promise<MenuItem> {
    const item = await this.findItemById(itemId);

    const updated = { ...item, ...dto };
    return this.itemRepository.save(updated);
  }

  async deleteItem(itemId: string): Promise<void> {
    const item = await this.findItemById(itemId);
    await this.itemRepository.remove(item);
  }

  async createVariant(itemId: string, dto: CreateMenuItemVariantDto): Promise<MenuItemVariant> {
    const item = await this.findItemById(itemId);

    const variant = this.variantRepository.create({
      itemId: item.id,
      groupName: dto.groupName,
      name: dto.name,
      priceModifier: dto.priceModifier ?? 0,
      isAvailable: dto.isAvailable ?? true,
      sortOrder: dto.sortOrder ?? 0,
    });

    return this.variantRepository.save(variant);
  }

  async updateVariant(variantId: string, dto: Partial<CreateMenuItemVariantDto>): Promise<MenuItemVariant> {
    const variant = await this.findVariantById(variantId);

    const updated = { ...variant, ...dto };
    return this.variantRepository.save(updated);
  }

  async toggleAvailability(itemId: string): Promise<MenuItem> {
    const item = await this.findItemById(itemId);

    const updated = { ...item, isAvailable: !item.isAvailable };
    return this.itemRepository.save(updated);
  }

  private async findMenuByMerchant(merchantId: string): Promise<Menu> {
    const menu = await this.menuRepository.findOne({
      where: { merchantId, isActive: true },
    });

    if (!menu) {
      throw new NotFoundException('Menu not found for this merchant');
    }

    return menu;
  }

  private async findCategoryById(categoryId: string): Promise<MenuCategory> {
    const category = await this.categoryRepository.findOne({
      where: { id: categoryId },
    });

    if (!category) {
      throw new NotFoundException('Menu category not found');
    }

    return category;
  }

  private async findItemById(itemId: string): Promise<MenuItem> {
    const item = await this.itemRepository.findOne({
      where: { id: itemId },
    });

    if (!item) {
      throw new NotFoundException('Menu item not found');
    }

    return item;
  }

  private async findVariantById(variantId: string): Promise<MenuItemVariant> {
    const variant = await this.variantRepository.findOne({
      where: { id: variantId },
    });

    if (!variant) {
      throw new NotFoundException('Menu item variant not found');
    }

    return variant;
  }
}
