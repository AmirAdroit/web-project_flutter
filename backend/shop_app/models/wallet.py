from django.db import models, transaction
from django.db.models import F
from django.conf import settings
from django.core.exceptions import ValidationError

class Wallet(models.Model):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='wallet')
    balance = models.DecimalField(max_digits=10, decimal_places=2, default=0.00)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        verbose_name = 'کیف پول'
        verbose_name_plural = 'کیف پول‌ها'

    def __str__(self):
        return f"کیف پول {self.user.username}"

    def deposit(self, amount):
        if amount <= 0:
            raise ValidationError("مقدار واریز باید مثبت باشد.")
        
        with transaction.atomic():
            wallet_to_update = Wallet.objects.select_for_update().get(pk=self.pk)
            max_allowed = 10**(10 - 2)
            if (wallet_to_update.balance + amount) >= max_allowed:
                raise ValidationError("موجودی کیف پول نمی‌تواند از حد مجاز بیشتر شود.")

            
            wallet_to_update.balance += amount
            wallet_to_update.save()
            
            WalletTransaction.objects.create(wallet=self, amount=amount, transaction_type='credit')
            
        self.refresh_from_db()

    def withdraw(self, amount):
        if amount <= 0:
            raise ValidationError("مقدار برداشت باید مثبت باشد.")
        with transaction.atomic():
            wallet_to_update = Wallet.objects.select_for_update().get(pk=self.pk)
            if wallet_to_update.balance < amount:
                raise ValidationError("موجودی کیف پول کافی نیست.")
            wallet_to_update.balance = F('balance') - amount
            wallet_to_update.save()
            WalletTransaction.objects.create(wallet=self, amount=amount, transaction_type='debit')
        self.refresh_from_db()

class WalletTransaction(models.Model):
    wallet = models.ForeignKey(Wallet, related_name='transactions', on_delete=models.CASCADE)
    amount = models.DecimalField(max_digits=10, decimal_places=2)
    transaction_type = models.CharField(max_length=10, choices=[('credit', 'واریز'), ('debit', 'برداشت')])
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name = 'تراکنش کیف پول'
        verbose_name_plural = 'تراکنش‌های کیف پول'
        ordering = ['-created_at']

    def __str__(self):
        return f"{self.get_transaction_type_display()} به مبلغ {self.amount} برای {self.wallet.user.username}"