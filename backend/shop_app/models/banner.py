from django.db import models
class Banner(models.Model):
    title = models.CharField(max_length=200, verbose_name='عنوان')
    image = models.ImageField(upload_to='banners/', verbose_name='تصویر بنر')
    link_url = models.URLField(max_length=500, blank=True, null=True, verbose_name='لینک مقصد (اختیاری)')
    is_active = models.BooleanField(default=True, verbose_name='فعال باشد؟')
    display_order = models.PositiveIntegerField(default=0, verbose_name='ترتیب نمایش')

    class Meta:
        verbose_name = 'بنر'
        verbose_name_plural = 'بنرها'
        ordering = ['display_order']

    def __str__(self):
        return self.title