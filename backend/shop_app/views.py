# shop_app/views.py
from rest_framework import viewsets, status, generics, filters
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, IsAdminUser, AllowAny
from django_filters.rest_framework import DjangoFilterBackend
from django.core.exceptions import ValidationError
from rest_framework.views import APIView
from django.db.models import Q
from django.utils import timezone
from decimal import Decimal, InvalidOperation
from datetime import timedelta
from django.db.models import Sum, Count
from django.db.models.functions import TruncDay, TruncMonth
from rest_framework.authentication import SessionAuthentication, BasicAuthentication
from rest_framework_simplejwt.authentication import JWTAuthentication
from .models import (
    Product, Category, Coupon, Order, UserProfile, Wallet, WalletTransaction,
    Cart, CartItem, AttributeType, ProductAttribute, Tag, CustomUser, Banner, OrderItem ,ProductReview 
)
from django.db import transaction
from .serializers import (
    ApplyCouponSerializer, BannerSerializer, ProductSerializer, CategorySerializer, CouponSerializer, OrderSerializer, UserProfileNestedSerializer, UserUpdateSerializer,
    WalletSerializer, WalletTransactionSerializer, CartSerializer, AddToCartSerializer,
    AttributeTypeSerializer, ProductAttributeSerializer, TagSerializer, TransactionAmountSerializer,
    CompleteUserSerializer, UserRegistrationSerializer, ProductReviewSerializer 
)
from .filter import ProductFilter
from .filter import OrderFilter
from .permissions import IsOwnerOrReadOnly 


class RegisterView(generics.CreateAPIView):
    queryset = CustomUser.objects.all()
    permission_classes = [AllowAny]
    serializer_class = UserRegistrationSerializer


class UserViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = CustomUser.objects.all()
    
    def get_serializer_class(self):
        if self.action == 'me' and self.request.method in ['PUT', 'PATCH']:
            return UserUpdateSerializer
        if self.action == 'profile':
            return UserProfileNestedSerializer
        return CompleteUserSerializer

    def get_permissions(self):
        if self.action in ['me', 'profile']:
            self.permission_classes = [IsAuthenticated]
        else:
            self.permission_classes = [IsAdminUser]
        return super().get_permissions()

    @action(detail=False, methods=['get', 'put', 'patch'], url_path='me')
    def me(self, request):
        user = request.user
        if request.method == 'GET':
            serializer = CompleteUserSerializer(user)
            return Response(serializer.data)
        elif request.method in ['PUT', 'PATCH']:
            serializer = self.get_serializer(user, data=request.data, partial=request.method == 'PATCH')
            serializer.is_valid(raise_exception=True)
            serializer.save()
            return Response(CompleteUserSerializer(user).data)
    
    @action(detail=False, methods=['get', 'put', 'patch'], url_path='profile')
    def profile(self, request):
        profile, created = UserProfile.objects.get_or_create(user=request.user)
        if request.method == 'GET':
            serializer = self.get_serializer(profile)
            return Response(serializer.data)
        elif request.method in ['PUT', 'PATCH']:
            serializer = self.get_serializer(profile, data=request.data, partial=request.method == 'PATCH')
            serializer.is_valid(raise_exception=True)
            serializer.save()
            return Response(serializer.data)



class WalletViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = WalletSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Wallet.objects.filter(user=self.request.user)

    @action(detail=True, methods=['post'], url_path='deposit')
    def deposit(self, request, pk=None):
        wallet = self.get_object()
        serializer = TransactionAmountSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        amount = serializer.validated_data['amount']
        try:
            wallet.deposit(amount=amount)
        except ValidationError as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)
        return Response(self.get_serializer(wallet).data, status=status.HTTP_200_OK)

    @action(detail=True, methods=['post'], url_path='withdraw')
    def withdraw(self, request, pk=None):
        wallet = self.get_object()
        serializer = TransactionAmountSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        amount = serializer.validated_data['amount']
        try:
            wallet.withdraw(amount=amount)
        except ValidationError as e:
            error_message = getattr(e, 'message', str(e))
            return Response({'error': error_message}, status=status.HTTP_400_BAD_REQUEST)
        return Response(self.get_serializer(wallet).data, status=status.HTTP_200_OK)



class ProductViewSet(viewsets.ModelViewSet):

    queryset = Product.objects.filter(temp=False)
    serializer_class = ProductSerializer
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_class = ProductFilter
    search_fields = ['name', 'description']
    ordering_fields = ['created_at', 'price', 'name']
    @action(detail=False, methods=['get'], url_path='discounted')
    def discounted(self, request):
        now = timezone.now()
        
        products = self.get_queryset().filter(
            discount_percentage__isnull=False,
            discount_percentage__gt=0
        ).filter(
            Q(discount_end_date__isnull=True) | Q(discount_end_date__gte=now)
        )

        page = self.paginate_queryset(products)
        if page is not None:
            serializer = self.get_serializer(page, many=True)
            return self.get_paginated_response(serializer.data)

        serializer = self.get_serializer(products, many=True)
        return Response(serializer.data)


class CategoryViewSet(viewsets.ModelViewSet):
    serializer_class = CategorySerializer
    queryset = Category.objects.filter(parent__isnull=True)
    
class CategoryProductsView(APIView):

    def get_all_children_ids(self, category):
        ids = [category.id]
        for child in category.children.all():
            ids.extend(self.get_all_children_ids(child))
        return ids

    def get(self, request, pk, format=None):
        try:
            main_category = Category.objects.get(pk=pk)
        except Category.DoesNotExist:
            return Response({"error": "Category not found"}, status=404)
        category_ids = self.get_all_children_ids(main_category)
        products = Product.objects.filter(category_id__in=category_ids, temp=False)
        serializer = ProductSerializer(products, many=True, context={'request': request})
        return Response(serializer.data)

class UserProfileViewSet(viewsets.ModelViewSet):
    queryset = UserProfile.objects.all()
    serializer_class = UserProfileNestedSerializer

class CouponViewSet(viewsets.ModelViewSet):
    queryset = Coupon.objects.all()
    serializer_class = CouponSerializer

class ProductReviewViewSet(viewsets.ModelViewSet):
    """
    ViewSet for creating and listing product reviews.
    """
    queryset = ProductReview.objects.all()
    serializer_class = ProductReviewSerializer
    permission_classes = [IsOwnerOrReadOnly]

    def get_queryset(self):
        if 'product_id' in self.request.query_params:
            product_id = self.request.query_params['product_id']
            return ProductReview.objects.filter(product_id=product_id)
        return ProductReview.objects.all()

    def perform_create(self, serializer):
        product_id = self.request.data.get('product')
        product = Product.objects.get(id=product_id)
        
        serializer.save(user=self.request.user, product=product)
        
class OrderViewSet(viewsets.ModelViewSet):
    serializer_class = OrderSerializer
    permission_classes = [IsAuthenticated]
    
    filter_backends = [DjangoFilterBackend]
    filterset_class = OrderFilter

    def get_queryset(self):

        user = self.request.user
        queryset = Order.objects.filter(customer=user)

        status_query = self.request.query_params.get('status', None)
        if status_query:
            statuses = status_query.split(',')
            queryset = queryset.filter(status__in=statuses)

        return queryset

    @action(detail=False, methods=['post'], url_path='create-from-cart')
    def create_from_cart(self, request):
        user = request.user
        
        try:
            cart = user.cart
            cart_items = cart.items.all()
            if not cart_items.exists():
                return Response({"error": "سبد خرید شما خالی است."}, status=status.HTTP_400_BAD_REQUEST)
        except Cart.DoesNotExist:
            return Response({"error": "سبد خرید یافت نشد."}, status=status.HTTP_404_NOT_FOUND)

        subtotal = Decimal('0.00')
        for item in cart_items:
            try:
                price = Decimal(item.product.final_price)
                subtotal += price * item.quantity
            except (InvalidOperation, TypeError, AttributeError):
                return Response({
                    "error": f"محصول '{item.product.name}' دارای قیمت نامعتبر است. لطفاً سبد خرید خود را بررسی کنید."
                }, status=status.HTTP_400_BAD_REQUEST)
        
        final_total = subtotal
        used_coupon = None
        coupon_code = request.data.get('coupon_code')

        if coupon_code:
            try:
                coupon = Coupon.objects.get(code__iexact=coupon_code)
                if coupon.is_valid(subtotal, user):
                    used_coupon = coupon
                    final_total -= (Decimal(coupon.discount_percentage) / Decimal(100)) * subtotal

            except Coupon.DoesNotExist:
                pass 

        try:
            wallet = user.wallet
            if wallet.balance < final_total:
                return Response({"error": "موجودی کیف پول شما کافی نیست."}, status=status.HTTP_400_BAD_REQUEST)
        except Wallet.DoesNotExist:
            return Response({"error": "کیف پول برای این کاربر یافت نشد."}, status=status.HTTP_400_BAD_REQUEST)

        try:
            with transaction.atomic():
                order = Order.objects.create(
                    customer=user, 
                    total_amount=final_total, 
                    status='PROCESSING',
                    coupon=used_coupon
                )
                
                for cart_item in cart_items:
                    order_item = OrderItem.objects.create(
                        order=order,
                        product=cart_item.product,
                        quantity=cart_item.quantity,
                        price_at_purchase=cart_item.product.final_price
                    )
                    order_item.attributes.set(cart_item.attributes.all())
                if used_coupon:
                    used_coupon.used_by.add(user)
                if final_total > 0:
                    wallet.withdraw(final_total)
                
                cart.items.all().delete()

            serializer = self.get_serializer(order)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": f"خطا در پردازش نهایی سفارش: {str(e)}"}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

class CartViewSet(viewsets.GenericViewSet):

    permission_classes = [IsAuthenticated]

    def get_cart(self, user):
        cart, created = Cart.objects.get_or_create(user=user)
        return cart
        
    def get_serializer_class(self):
        if self.action in ['add_to_cart', 'remove_from_cart']:
            return AddToCartSerializer
        return CartSerializer

    def list(self, request, *args, **kwargs):
        cart = self.get_cart(request.user)
        serializer = self.get_serializer(cart)
        return Response(serializer.data)
    
    @action(detail=False, methods=['post'], url_path='apply-coupon')
    def apply_coupon(self, request):
        serializer = ApplyCouponSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        code = serializer.validated_data['code']

        try:
            coupon = Coupon.objects.get(code__iexact=code)
        except Coupon.DoesNotExist:
            return Response({"error": "کد تخفیف نامعتبر است."}, status=status.HTTP_404_NOT_FOUND)

        cart = self.get_cart(request.user)
        subtotal = sum(item.product.final_price * item.quantity for item in cart.items.all())

        if not coupon.is_valid(subtotal, request.user):
            return Response({"error": "این کد تخفیف برای شما معتبر نیست."}, status=status.HTTP_400_BAD_REQUEST)

        discount_amount = (coupon.discount_percentage / 100) * subtotal
        final_total = subtotal - discount_amount

        return Response({
            "message": "کد تخفیف با موفقیت اعمال شد.",
            "subtotal": subtotal,
            "discount_amount": discount_amount,
            "final_total": final_total
        })
    @action(detail=False, methods=['post'], url_path='add')
    def add_to_cart(self, request):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        product_id = serializer.validated_data['product_id']
        quantity = serializer.validated_data['quantity']
        attribute_ids = serializer.validated_data.get('attribute_ids', [])

        try:
            product = Product.objects.get(id=product_id)
        except Product.DoesNotExist:
            return Response({"error": "محصول یافت نشد."}, status=status.HTTP_404_NOT_FOUND)

        cart = self.get_cart(request.user)
        
        item_to_update = None
        for item in CartItem.objects.filter(cart=cart, product=product):
            item_attrs = set(item.attributes.values_list('id', flat=True))
            if item_attrs == set(attribute_ids):
                item_to_update = item
                break
        
        if item_to_update:
            item_to_update.quantity += quantity
            item_to_update.save()
        else:
            new_item = CartItem.objects.create(cart=cart, product=product, quantity=quantity)
            if attribute_ids:
                new_item.attributes.set(attribute_ids)
        
        cart_serializer = CartSerializer(cart)
        return Response(cart_serializer.data, status=status.HTTP_200_OK)

    @action(detail=False, methods=['post'], url_path='remove')
    def remove_from_cart(self, request):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        product_id = serializer.validated_data['product_id']
        quantity = serializer.validated_data['quantity']
        attribute_ids = serializer.validated_data.get('attribute_ids', [])

        cart = self.get_cart(request.user)
        
        item_to_remove = None
        for item in CartItem.objects.filter(cart=cart, product_id=product_id):
            item_attrs = set(item.attributes.values_list('id', flat=True))
            if item_attrs == set(attribute_ids):
                item_to_remove = item
                break
        
        if not item_to_remove:
            return Response({"error": "این آیتم با این ویژگی‌ها در سبد خرید شما نیست."}, status=status.HTTP_404_NOT_FOUND)

        if item_to_remove.quantity > quantity:
            item_to_remove.quantity -= quantity
            item_to_remove.save()
        else:
            item_to_remove.delete()

        cart_serializer = CartSerializer(cart)
        return Response(cart_serializer.data, status=status.HTTP_200_OK)
    
class AttributeTypeViewSet(viewsets.ModelViewSet):
    queryset = AttributeType.objects.all()
    serializer_class = AttributeTypeSerializer

class ProductAttributeViewSet(viewsets.ModelViewSet):
    queryset = ProductAttribute.objects.all()
    serializer_class = ProductAttributeSerializer

class TagViewSet(viewsets.ModelViewSet):
    queryset = Tag.objects.all()
    serializer_class = TagSerializer


class WalletTransactionViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = WalletTransactionSerializer
    permission_classes = [IsAuthenticated]
    def get_queryset(self):
        user = self.request.user
        if hasattr(user, 'wallet'):
            return WalletTransaction.objects.filter(wallet=user.wallet)
        return WalletTransaction.objects.none()
    
class BannerViewSet(viewsets.ReadOnlyModelViewSet):

    queryset = Banner.objects.filter(is_active=True).order_by('display_order')
    serializer_class = BannerSerializer
    permission_classes = [AllowAny] 
class SalesSummaryView(APIView):
    authentication_classes = [SessionAuthentication, JWTAuthentication]
    permission_classes = [IsAdminUser]

    def get(self, request, *args, **kwargs):
        today = timezone.now().date()
        current_month = today.month
        current_year = today.year

        delivered_orders = Order.objects.filter(status='DELIVERED')

        daily_summary = delivered_orders.filter(created_at__date=today).aggregate(
            total_sales=Sum('total_amount'),
            order_count=Count('id')
        )
        monthly_summary = delivered_orders.filter(created_at__year=current_year, created_at__month=current_month).aggregate(
            total_sales=Sum('total_amount'),
            order_count=Count('id')
        )
        yearly_summary = delivered_orders.filter(created_at__year=current_year).aggregate(
            total_sales=Sum('total_amount'),
            order_count=Count('id')
        )
        
        # --- محاسبه جدید: درآمد کل ---
        total_revenue = delivered_orders.aggregate(total=Sum('total_amount'))['total'] or 0

        return Response({
            'daily': {
                'sales': daily_summary['total_sales'] or 0,
                'count': daily_summary['order_count'] or 0,
            },
            'monthly': {
                'sales': monthly_summary['total_sales'] or 0,
                'count': monthly_summary['order_count'] or 0,
            },
            'yearly': {
                'sales': yearly_summary['total_sales'] or 0,
                'count': yearly_summary['order_count'] or 0,
            },
            'total_revenue': total_revenue,
        })

class SalesOverTimeView(APIView):
    authentication_classes = [SessionAuthentication, JWTAuthentication]
    permission_classes = [IsAdminUser]
    def get(self, request, *args, **kwargs):
        period = request.query_params.get('period', 'daily')
        
        queryset = Order.objects.filter(status='DELIVERED')

        if period == 'daily':
            start_date = timezone.now() - timedelta(days=30)
            trunc_func = TruncDay('created_at')
            date_format = "%Y-%m-%d"
        elif period == 'monthly':
            start_date = timezone.now() - timedelta(days=365)
            trunc_func = TruncMonth('created_at')
            date_format = "%Y-%m"
        else:
            return Response({"error": "Period must be 'daily' or 'monthly'."}, status=400)

        report = (
            queryset.filter(created_at__gte=start_date)
            .annotate(period_start=trunc_func)
            .values('period_start')
            .annotate(total_sales=Sum('total_amount'))
            .order_by('period_start')
        )
        
        formatted_report = [
            {
                "period": item['period_start'].strftime(date_format),
                "total_sales": item['total_sales']
            }
            for item in report
        ]

        return Response(formatted_report)