import { ApiProperty, ApiPropertyOptional, PartialType } from '@nestjs/swagger';
import { SaleUnit } from '@prisma/client';
import { IsBoolean, IsEnum, IsInt, IsNotEmpty, IsNumber, IsOptional, IsPositive, IsString, IsUUID, Matches, Min } from 'class-validator';

const CODE_RULE = /^[A-Z0-9-]{2,20}$/;
const CODE_MSG = 'El código debe tener 2–20 caracteres: mayúsculas, números o guion';

export class CreateCategoryDto {
  @ApiProperty({ example: 'ENT' })
  @Matches(CODE_RULE, { message: CODE_MSG })
  code: string;

  @ApiProperty({ example: 'Pollo entero' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  description?: string;
}

export class UpdateCategoryDto extends PartialType(CreateCategoryDto) {
  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class CreateProductDto {
  @ApiProperty({ example: 'PE-SOF' })
  @Matches(CODE_RULE, { message: CODE_MSG })
  code: string;

  @ApiProperty({ example: 'Pollo entero SOFIA' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ example: 'SOFIA' })
  @IsOptional()
  @IsString()
  brand?: string;

  @ApiProperty()
  @IsUUID()
  categoryId: string;

  @ApiPropertyOptional({ enum: SaleUnit, default: SaleUnit.KG })
  @IsOptional()
  @IsEnum(SaleUnit)
  saleUnit?: SaleUnit;

  @ApiPropertyOptional({ description: 'Peso aproximado de un canastillo lleno: si tiene valor, el producto se vende también por canastillo (null = no)', example: 22 })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 3 })
  @IsPositive()
  kgPerCrate?: number | null;

  @ApiPropertyOptional({ description: 'Pollos que lleva un canastillo de este producto (ej. grande 10, mediano 12, pequeño 15); también habilita la venta por canastillo (null = no)', example: 10 })
  @IsOptional()
  @IsInt()
  @IsPositive()
  unitsPerCrate?: number | null;

  @ApiPropertyOptional({ description: 'Vida útil mínima en días: desde ahí el lote se marca "por vencer" (null = sin dato)', example: 3 })
  @IsOptional()
  @IsInt()
  @IsPositive()
  shelfLifeMinDays?: number | null;

  @ApiPropertyOptional({ description: 'Vida útil máxima en días: prellena el vencimiento al recibir (null = sin dato)', example: 5 })
  @IsOptional()
  @IsInt()
  @IsPositive()
  shelfLifeMaxDays?: number | null;

  @ApiPropertyOptional({ description: 'Stock mínimo en kg para alerta (0 = sin alerta)', example: 100 })
  @IsOptional()
  @IsNumber({ maxDecimalPlaces: 3 })
  @Min(0)
  minStockKg?: number;
}

export class UpdateProductDto extends PartialType(CreateProductDto) {
  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class CreateSupplierDto {
  @ApiProperty({ example: 'Granja Avícola El Rosal' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiPropertyOptional({ description: 'NIT o documento' })
  @IsOptional()
  @IsString()
  taxId?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  phone?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  address?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  contactName?: string;
}

export class UpdateSupplierDto extends PartialType(CreateSupplierDto) {
  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}
