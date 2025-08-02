from django.db.models import Count, Q
from rest_framework import serializers
from rest_framework.validators import UniqueValidator
from .models import (
    CustomUser, UserProfile, Category, Product, ProductImage, AttributeType,
    ProductAttribute, Tag, ProductLike, Cart, CartItem, Coupon, Order,
    Wallet, WalletTransaction, Banner, OrderItem, ProductReview 
)

# ==========================================================
# سریالایزرهای کمکی و تودرتو (Nested)
# ==========================================================

class WalletNestedSerializer(serializers.ModelSerializer):
    class Meta:
        model = Wallet
        fields = ['id', 'balance']

class UserProfileNestedSerializer(serializers.ModelSerializer):
    class Meta:
        model = UserProfile
        fields = ['id','address']


# ==========================================================
# سریالایزر اصلی برای نمایش اطلاعات کامل کاربر (برای صفحه پروفایل)
# ==========================================================

class CompleteUserSerializer(serializers.ModelSerializer):

    profile = UserProfileNestedSerializer(read_only=True)
    wallet = WalletNestedSerializer(read_only=True)
    orders_summary = serializers.SerializerMethodField()

    class Meta:
        model = CustomUser
        fields = [
            'id', 'username', 'email', 'phone_number',
            'first_name', 'last_name', 'profile', 'wallet', 'orders_summary',
            'orders_summary'
        ]

    def get_orders_summary(self, obj):
        summary = obj.orders.aggregate(
            delivered_count=Count('id', filter=Q(status='DELIVERED')),
            processing_count=Count('id', filter=Q(status__in=['PROCESSING', 'SHIPPED'])),
            cancelled_count=Count('id', filter=Q(status='CANCELLED'))
        )
        return summary


# ==========================================================
# سریالایزر فقط برای ثبت نام کاربر جدید
# ==========================================================

class UserRegistrationSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, required=True, style={'input_type': 'password'})

    class Meta:
        model = CustomUser
        fields = ['id', 'username', 'email', 'phone_number', 'first_name', 'last_name', 'password']
        extra_kwargs = {
            'username': {'validators': [UniqueValidator(queryset=CustomUser.objects.all(), message="این نام کاربری قبلا استفاده شده.")]},
            'email': {'required': True, 'validators': [UniqueValidator(queryset=CustomUser.objects.all(), message="این ایمیل قبلا استفاده شده.")]}
        }

    def create(self, validated_data):
        user = CustomUser.objects.create_user(**validated_data)
        return user


# ==========================================================
# سایر سریالایزرهای برنامه (برای حفظ ساختار قبلی شما)
# ==========================================================

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomUser
        fields = ['id', 'username', 'first_name', 'last_name']



class ProductImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProductImage
        fields = ['id', 'image', 'is_primary']

class AttributeTypeSerializer(serializers.ModelSerializer):
    class Meta:
        model = AttributeType
        fields = ['id', 'name']

class ProductAttributeSerializer(serializers.ModelSerializer):
    attribute_type = AttributeTypeSerializer(read_only=True)
    attribute_type_id = serializers.PrimaryKeyRelatedField(queryset=AttributeType.objects.all(), source='attribute_type', write_only=True)

    class Meta:
        model = ProductAttribute
        fields = ['id', 'attribute_type', 'attribute_type_id', 'attribute_value']

class TagSerializer(serializers.ModelSerializer):
    class Meta:
        model = Tag
        fields = ['id', 'name']

class CategorySerializer(serializers.ModelSerializer):
    children = serializers.SerializerMethodField()

    class Meta:
        model = Category
        fields = ['id', 'name', 'image', 'parent', 'children']

    def get_children(self, obj):
        children_queryset = Category.objects.filter(parent=obj)
        serializer = CategorySerializer(children_queryset, many=True)
        return serializer.data
    
class TransactionAmountSerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=10, decimal_places=2, required=True)

    def validate_amount(self, value):
        if value <= 0:
            raise serializers.ValidationError("مبلغ باید بزرگتر از صفر باشد.")
        return value

class WalletTransactionSerializer(serializers.ModelSerializer):
    transaction_type_display = serializers.CharField(source='get_transaction_type_display', read_only=True)

    class Meta:
        model = WalletTransaction
        fields = ['id', 'amount', 'transaction_type', 'transaction_type_display', 'created_at']
        read_only_fields = ['transaction_type', 'transaction_type_display', 'created_at']

class ProductSerializer(serializers.ModelSerializer):
    images = ProductImageSerializer(many=True, read_only=True)
    attributes = ProductAttributeSerializer(many=True, read_only=True)
    tags = TagSerializer(many=True, read_only=True)
    category = CategorySerializer(read_only=True)
    primary_image = serializers.SerializerMethodField()
    average_rating = serializers.FloatField(read_only=True)
    reviews_count = serializers.IntegerField(read_only=True)
    final_price = serializers.DecimalField(max_digits=14, decimal_places=2, read_only=True)
    is_on_sale = serializers.BooleanField(read_only=True)

    class Meta:
        model = Product
        fields = [
            'id', 'name', 'description', 'price', 
            'final_price', 'is_on_sale', 'discount_percentage', 'discount_end_date',
            'stock', 'category', 'created_at', 'updated_at', 
            'images', 'attributes', 'tags', 'primary_image','average_rating', 'reviews_count'
        ]

    def get_primary_image(self, obj):
        primary = obj.images.filter(is_primary=True).first()
        if primary:
            return ProductImageSerializer(primary).data
        elif obj.images.exists():
            return ProductImageSerializer(obj.images.first()).data
        return None

class CouponSerializer(serializers.ModelSerializer):
    class Meta:
        model = Coupon
        fields = ['id', 'code', 'discount_percentage', 'min_order_amount', 'expiry_date']


class OrderItemSerializer(serializers.ModelSerializer):
    product = ProductSerializer(read_only=True)
    attributes = ProductAttributeSerializer(many=True, read_only=True)

    class Meta:
        model = OrderItem
        fields = ['id', 'product', 'quantity', 'price_at_purchase', 'attributes']


class OrderSerializer(serializers.ModelSerializer):
    items = OrderItemSerializer(many=True, read_only=True)
    customer = UserSerializer(read_only=True)
    coupon = CouponSerializer(read_only=True)

    class Meta:
        model = Order
        fields = ['id', 'customer', 'items', 'total_amount', 'status', 'created_at', 'updated_at', '']
class ProductReviewSerializer(serializers.ModelSerializer):
    user = UserSerializer(read_only=True)
    product = ProductSerializer(read_only=True)

    class Meta:
        model = ProductReview
        fields = ['id', 'user', 'product', 'rating', 'comment', 'created_at']
        read_only_fields = ['user']
        extra_kwargs = {
            'product': {'write_only': True}
        }

class WalletSerializer(serializers.ModelSerializer):
    transactions = WalletTransactionSerializer(many=True, read_only=True)
    user = serializers.StringRelatedField(read_only=True)

    class Meta:
        model = Wallet
        fields = ['id', 'user', 'balance', 'created_at', 'updated_at', 'transactions']

class UserUpdateSerializer(serializers.ModelSerializer):

    class Meta:
        model = CustomUser
        fields = ['first_name', 'last_name', 'phone_number']

class BannerSerializer(serializers.ModelSerializer):
    class Meta:
        model = Banner
        fields = ['id', 'title', 'image', 'link_url']

class AddToCartSerializer(serializers.Serializer):
    product_id = serializers.IntegerField()
    quantity = serializers.IntegerField(min_value=1)
    attribute_ids = serializers.ListField(
        child=serializers.IntegerField(), required=False, default=[]
    )
class ApplyCouponSerializer(serializers.Serializer):
    code = serializers.CharField(max_length=50)
class CartItemSerializer(serializers.ModelSerializer):
    product = ProductSerializer(read_only=True)
    product_id = serializers.PrimaryKeyRelatedField(
        queryset=Product.objects.all(), source='product', write_only=True
    )
    attributes = ProductAttributeSerializer(many=True, read_only=True)

    class Meta:
        model = CartItem
        fields = ['id', 'product', 'product_id', 'quantity', 'attributes']

class CartSerializer(serializers.ModelSerializer):
    items = CartItemSerializer(many=True, read_only=True)

    class Meta:
        model = Cart
        fields = ['id', 'user', 'created_at', 'updated_at', 'items']