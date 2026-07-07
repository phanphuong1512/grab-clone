import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Product } from '../../database/entities/product.entity';
import { ProductCategory } from '../../database/entities/product-category.entity';
import { CreateProductDto } from './dto/create-product.dto';

@Injectable()
export class ProductService {
  constructor(
    @InjectRepository(Product)
    private readonly productRepo: Repository<Product>,
    @InjectRepository(ProductCategory)
    private readonly categoryRepo: Repository<ProductCategory>,
  ) {}

  async create(storeId: string, dto: CreateProductDto): Promise<Product> {
    const category = await this.categoryRepo.findOne({ where: { id: dto.categoryId, storeId } });
    if (!category) throw new NotFoundException('Category not found in this store');

    const product = this.productRepo.create({ ...dto, storeId });
    return this.productRepo.save(product);
  }

  async update(id: string, storeId: string, dto: Partial<CreateProductDto>): Promise<Product> {
    const product = await this.productRepo.findOne({ where: { id, storeId } });
    if (!product) throw new NotFoundException('Product not found');
    Object.assign(product, dto);
    return this.productRepo.save(product);
  }

  async delete(id: string, storeId: string): Promise<void> {
    const result = await this.productRepo.delete({ id, storeId });
    if (result.affected === 0) throw new NotFoundException('Product not found');
  }

  async updateStock(productId: string, quantityChange: number): Promise<Product> {
    const product = await this.productRepo.findOne({ where: { id: productId } });
    if (!product) throw new NotFoundException('Product not found');

    const newQty = product.stockQuantity + quantityChange;
    if (newQty < 0) throw new BadRequestException('Insufficient stock');

    product.stockQuantity = newQty;
    if (newQty === 0) product.isAvailable = false;
    return this.productRepo.save(product);
  }

  async toggleAvailability(id: string, storeId: string): Promise<Product> {
    const product = await this.productRepo.findOne({ where: { id, storeId } });
    if (!product) throw new NotFoundException('Product not found');
    product.isAvailable = !product.isAvailable;
    return this.productRepo.save(product);
  }

  async getById(id: string): Promise<Product> {
    const product = await this.productRepo.findOne({ where: { id } });
    if (!product) throw new NotFoundException('Product not found');
    return product;
  }
}
