from django.db import models
from django.utils import timezone
class Product(models.Model):
    name = models.CharField(max_length=200, verbose_name='نام محصول')
    description = models.TextField(verbose_name='توضیحات')
    price = models.DecimalField(max_digits=14, decimal_places=2, verbose_name='قیمت')
    stock = models.PositiveIntegerField(verbose_name='موجودی')
    category = models.ForeignKey(
        'Category', on_delete=models.CASCADE, related_name='products', verbose_name='دسته‌بندی'
        )
    tags = models.ManyToManyField('Tag', related_name='products', verbose_name='برچسب‌ها', blank=True)
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='ایجاد شده در')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='آخرین بروزرسانی')
    is_featured = models.BooleanField(default=False, verbose_name='ویژه')
    display_order = models.PositiveIntegerField(default=0, verbose_name='ترتیب نمایش')
    temp = models.BooleanField(default=False, verbose_name='حذف موقت')
    discount_percentage = models.DecimalField(
        max_digits=5, decimal_places=2, null=True, blank=True, verbose_name='درصد تخفیف'
    )
    discount_end_date = models.DateTimeField(
        null=True, blank=True, verbose_name='تاریخ انقضای تخفیف'
    )

    class Meta:
        verbose_name = 'محصول'
        verbose_name_plural = 'محصولات'
        ordering = ['-is_featured', 'display_order', '-created_at']

    def __str__(self):
        return self.name

    @property
    def is_on_sale(self):
        now = timezone.now()
        has_discount = self.discount_percentage is not None and self.discount_percentage > 0
        if not has_discount:
            return False
        if self.discount_end_date and self.discount_end_date < now:
            return False
        return True

    @property
    def final_price(self):
        if self.is_on_sale:
            discount_amount = (self.discount_percentage / 100) * self.price
            return self.price - discount_amount
        return self.price

    def primary_image(self):
        return self.images.filter(is_primary=True).first()

class ProductImage(models.Model):
    product = models.ForeignKey(Product, related_name='images', on_delete=models.CASCADE)
    image = models.ImageField(upload_to='product_images/')
    is_primary = models.BooleanField(default=False, verbose_name='تصویر اصلی')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        constraints = [models.UniqueConstraint(fields=['product', 'is_primary'], condition=models.Q(is_primary=True), name='unique_primary_image')]
        verbose_name = 'تصویر محصول'
        verbose_name_plural = 'تصاویر محصول'

    def __str__(self):
        return f"تصویر محصول {self.product.name}"

    

class AttributeType(models.Model):
    name = models.CharField(max_length=100, verbose_name='نوع ویژگی')

    class Meta:
        verbose_name = 'نوع ویژگی'
        verbose_name_plural = 'نوع‌های ویژگی'

    def __str__(self):
        return self.name


class ProductAttribute(models.Model):
    product = models.ForeignKey(Product, related_name='attributes', on_delete=models.CASCADE)
    attribute_type = models.ForeignKey(AttributeType, related_name='attributes', on_delete=models.CASCADE)
    attribute_value = models.CharField(max_length=100, verbose_name='مقدار ویژگی')

    class Meta:
        verbose_name = 'ویژگی محصول'
        verbose_name_plural = 'ویژگی‌های محصول'

    def __str__(self):
        return f"{self.product.name} - {self.attribute_type.name}: {self.attribute_value}"


class Tag(models.Model):
    name = models.CharField(max_length=50, verbose_name='برچسب')

    class Meta:
        verbose_name = 'برچسب'
        verbose_name_plural = 'برچسب‌ها'

    def __str__(self):
        return self.name


class ProductLike(models.Model):
    user = models.ForeignKey('CustomUser', on_delete=models.CASCADE, related_name='liked_products')
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name='likes')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('user', 'product')
        verbose_name = 'پسندیدن محصول'
        verbose_name_plural = 'پسندیدن‌های محصول'

    def __str__(self):
        return f'{self.user.username} liked {self.product.name}'
