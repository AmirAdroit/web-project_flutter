from django_filters import rest_framework as filters
from .models import Product, Tag, Order, Category
def get_all_children_ids(category_id):
    ids = [category_id]
    try:
        category = Category.objects.get(id=category_id)
        children = category.children.all()
        for child in children:
            ids.extend(get_all_children_ids(child.id))
    except Category.DoesNotExist:
        pass
    return ids
class CategoryFilter(filters.BaseInFilter, filters.NumberFilter):
    def filter(self, qs, value):
        if not value:
            return qs
        all_category_ids = []
        for category_id in value:
            all_category_ids.extend(get_all_children_ids(category_id))
        return qs.filter(category_id__in=list(set(all_category_ids)))

class ProductFilter(filters.FilterSet):
    min_price = filters.NumberFilter(field_name="price", lookup_expr='gte')
    max_price = filters.NumberFilter(field_name="price", lookup_expr='lte')
    category = CategoryFilter(field_name='category_id', lookup_expr='in')
    price__gte = filters.NumberFilter(field_name='price', lookup_expr='gte')
    price__lte = filters.NumberFilter(field_name='price', lookup_expr='lte')
    name = filters.CharFilter(field_name="name", lookup_expr='icontains')
    class Meta:
        model = Product
        fields = ['min_price', 'max_price', 'category', 'price__gte', 'price__lte', 'name']
class CharInFilter(filters.BaseInFilter, filters.CharFilter):
    pass

class OrderFilter(filters.FilterSet):
    status = CharInFilter(field_name='status', lookup_expr='in')

    class Meta:
        model = Order
        fields = ['status']
        
from django.apps import AppConfig
class ShopAppConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'shop_app'

    def ready(self):
        import shop_app.signals


