from django.db import models
from django.conf import settings
from django.utils import timezone

class Coupon(models.Model):
    code = models.CharField(max_length=20, unique=True, verbose_name='کد کوپن')
    discount_percentage = models.DecimalField(max_digits=5, decimal_places=2, verbose_name='درصد تخفیف')
    min_order_amount = models.DecimalField(max_digits=10, decimal_places=2, default=0, verbose_name='حداقل مبلغ سفارش')
    expiry_date = models.DateTimeField(verbose_name='تاریخ انقضا')
    used_by = models.ManyToManyField(settings.AUTH_USER_MODEL, related_name='used_coupons', blank=True)

    class Meta:
        verbose_name = 'کوپن'
        verbose_name_plural = 'کوپن‌ها'
    def is_valid(self, order_amount, user):
        if self.expiry_date < timezone.now():
            return False
        if order_amount < self.min_order_amount:
            return False
        if user in self.used_by.all():
            return False
        return True

    def __str__(self):
        return self.code


class Order(models.Model):
    STATUS_CHOICES = [
        ('PROCESSING', 'در حال پردازش'),
        ('DELIVERED', 'تحویل داده شده'),
        ('CANCELLED', 'لغو شده'),
    ]

    customer = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='orders')
    total_amount = models.DecimalField(max_digits=10, decimal_places=2, verbose_name='مبلغ کل')
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='PENDING', verbose_name='وضعیت')
    created_at = models.DateTimeField(auto_now_add=True, verbose_name='ایجاد شده در')
    updated_at = models.DateTimeField(auto_now=True, verbose_name='آخرین بروزرسانی')
    coupon = models.ForeignKey(
        Coupon, related_name='orders', on_delete=models.SET_NULL, null=True, blank=True, verbose_name='کوپن استفاده شده'
        )
    
    class Meta:
        verbose_name = 'سفارش'
        verbose_name_plural = 'سفارشات'
        ordering = ['-created_at']

    def __str__(self):
        return f"سفارش {self.id} - {self.customer.username}"

class OrderItem(models.Model):
    order = models.ForeignKey(Order, related_name='items', on_delete=models.CASCADE)
    product = models.ForeignKey('Product', on_delete=models.CASCADE)
    quantity = models.PositiveIntegerField(default=1)
    price_at_purchase = models.DecimalField(max_digits=10, decimal_places=2)
    attributes = models.ManyToManyField('ProductAttribute', blank=True)

    def __str__(self):
        return f"{self.product.name} (x{self.quantity}) در سفارش {self.order.id}"