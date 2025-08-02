from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    BannerViewSet, ProductViewSet, CategoryViewSet, CouponViewSet, OrderViewSet, UserProfileViewSet,
    WalletViewSet, WalletTransactionViewSet, CartViewSet,
    AttributeTypeViewSet, ProductAttributeViewSet, TagViewSet, UserViewSet, RegisterView, CategoryProductsView,ProductReviewViewSet,SalesSummaryView, SalesOverTimeView
)
from rest_framework_simplejwt.views import (
    TokenObtainPairView,
    TokenRefreshView,
)

router = DefaultRouter()

router.register(r'products', ProductViewSet, basename='product')
router.register(r'categories', CategoryViewSet, basename='category')
router.register(r'coupons', CouponViewSet, basename='coupon')
router.register(r'orders', OrderViewSet, basename='order')
router.register(r'wallets', WalletViewSet, basename='wallet')
router.register(r'wallet-transactions', WalletTransactionViewSet, basename='wallettransaction')
router.register(r'cart', CartViewSet, basename='cart')
router.register(r'attribute-types', AttributeTypeViewSet, basename='attributetype')
router.register(r'product-attributes', ProductAttributeViewSet, basename='productattribute')
router.register(r'tags', TagViewSet, basename='tag')
router.register(r'reviews', ProductReviewViewSet, basename='review')
router.register(r'users', UserViewSet, basename='user')
router.register(r'userprofile', UserProfileViewSet, basename='userprofile')
router.register(r'banners', BannerViewSet, basename='banner') 
urlpatterns = [
    path('', include(router.urls)),
    
    path('register/', RegisterView.as_view(), name='auth_register'),
    path('categories/<int:pk>/products/', CategoryProductsView.as_view(), name='category-products'),
    
    path('token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('reports/sales-summary/', SalesSummaryView.as_view(), name='sales-summary'),
    path('reports/sales-over-time/', SalesOverTimeView.as_view(), name='sales-over-time'),
]
