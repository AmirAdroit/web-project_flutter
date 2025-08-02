from decimal import InvalidOperation
from django.contrib import admin, messages
from django.contrib.auth.admin import UserAdmin
from django.contrib.auth import get_user_model
from django.core.exceptions import ValidationError
from .models import (
    Product, Category, ProductAttribute, Tag,
    Coupon, Order, UserProfile, Wallet, WalletTransaction,
    ProductImage, AttributeType, CustomUser, Banner, OrderItem
)

User = get_user_model()

@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ('name', "parent")
    search_fields = ('name',)
    list_filter = ('name',)

class ProductImageInline(admin.TabularInline):
    model = ProductImage
    extra = 1

@admin.register(Tag)
class ProductTagsAdmin(admin.ModelAdmin):
    model = Tag

class ProductAttributeInline(admin.TabularInline):
    model = ProductAttribute
    extra = 1
    fields = ['attribute_type', 'attribute_value']



@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = (
        'name',
        'price',
        'discount_percentage',
        'final_price', 
        'is_on_sale',  
        'stock',
        'category',
        'is_featured'
    )
    search_fields = ('name', 'category__name')
    list_filter = ('category', 'is_featured', "temp", 'tags')
    ordering = ['-created_at'] 
    
    fieldsets = (
        ('اطلاعات اصلی', {
            'fields': ('name', 'description', 'category', 'price', 'stock', 'tags')
        }),
        ('اطلاعات تخفیف', {
            'classes': ('collapse',), 
            'fields': ('discount_percentage', 'discount_end_date')
        }),
        ('تنظیمات نمایش', {
            'fields': ('is_featured', 'display_order', 'temp')
        }),
    )
    
    inlines = [ProductImageInline, ProductAttributeInline]
    filter_horizontal = ('tags',)

    @admin.display(boolean=True, description='تخفیف فعال؟')
    def is_on_sale(self, obj):
        return obj.is_on_sale
        
    @admin.display(description='قیمت نهایی')
    def final_price(self, obj):
        return obj.final_price


admin.site.register(AttributeType)

@admin.register(Coupon)
class CouponAdmin(admin.ModelAdmin):
    list_display = ('code', 'discount_percentage', 'min_order_amount', 'expiry_date')
    search_fields = ('code',)
    list_filter = ('expiry_date',)

class OrderItemInline(admin.TabularInline):
    model = OrderItem
    extra = 0
    readonly_fields = ('product', 'quantity', 'price_at_purchase', 'attributes_display')
    fields = ('product', 'quantity', 'price_at_purchase', 'attributes_display')
    can_delete = False
    can_add = False
    def attributes_display(self, obj):
        if not obj.attributes.exists():
            return "—"
        return " | ".join([f"{attr.attribute_type.name}: {attr.attribute_value}" for attr in obj.attributes.all()])
    attributes_display.short_description = 'ویژگی‌های انتخابی'

    def has_add_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


@admin.register(Order)
class OrderAdmin(admin.ModelAdmin):
    list_display = ('id', 'customer', 'total_amount', 'status', 'created_at')
    search_fields = ('customer__username', 'id')
    list_filter = ('status', 'created_at')
    list_editable = ('status',)
    inlines = [OrderItemInline]
    readonly_fields = ('customer', 'total_amount', 'created_at', 'updated_at')


@admin.register(Wallet)
class WalletAdmin(admin.ModelAdmin):
    list_display = ('user', 'safe_balance_display', 'updated_at')
    fields = ('user', 'balance')
    
    search_fields = ('user__username',)

    @admin.display(description='موجودی')
    def safe_balance_display(self, obj):
        try:

            return f"{obj.balance:,.0f} تومان"
        except (InvalidOperation, TypeError, ValueError):
            return "--- مقدار نامعتبر ---"
        
@admin.register(WalletTransaction)
class WalletTransactionAdmin(admin.ModelAdmin):
    list_display = ('wallet', 'amount', 'transaction_type', 'created_at')
    list_filter = ('transaction_type',)
    search_fields = ('wallet__user__username',)
    
    def get_readonly_fields(self, request, obj=None):
        if obj:
            return ['wallet', 'amount', 'transaction_type', 'created_at']
        return ['created_at']

    def save_model(self, request, obj: WalletTransaction, form, change):
        if not change:
            try:
                if obj.transaction_type == 'credit':
                    obj.wallet.deposit(amount=obj.amount)
                    self.message_user(request, f"مبلغ {obj.amount} با موفقیت به کیف پول واریز شد.", messages.SUCCESS)
                elif obj.transaction_type == 'debit':
                    obj.wallet.withdraw(amount=obj.amount)
                    self.message_user(request, f"مبلغ {obj.amount} با موفقیت از کیف پول برداشت شد.", messages.SUCCESS)
            except ValidationError as e:
                self.message_user(request, f"خطا در پردازش تراکنش: {e.messages[0]}", level=messages.ERROR)
        else:
            self.message_user(request, "تراکنش‌ها قابل ویرایش نیستند.", level=messages.WARNING)

@admin.register(CustomUser)
class CustomUserAdmin(UserAdmin):
    model = CustomUser
    list_display = ['username', 'email', 'first_name', 'last_name', 'phone_number', 'is_staff', 'is_active']
    search_fields = ['username', 'email', 'first_name', 'last_name', 'phone_number']
    ordering = ['id']
    fieldsets = UserAdmin.fieldsets + (
        ('اطلاعات اضافی', {'fields': ('phone_number',)}),
    )
    add_fieldsets = UserAdmin.add_fieldsets + (
        ('اطلاعات اضافی', {'fields': ('phone_number',)}),
    )

@admin.register(UserProfile)
class UserProfileAdmin(admin.ModelAdmin):
    list_display = ['user', 'address']
    search_fields = ['user__username', 'address']

@admin.register(Banner)
class BannerAdmin(admin.ModelAdmin):
    list_display = ('title', 'link_url', 'is_active', 'display_order')
    list_filter = ('is_active',)
    list_editable = ('is_active', 'display_order')

