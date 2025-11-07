from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from .models import User


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    # Fields to display in the list view
    list_display = ("username", "email", "role", "is_staff", "is_active", "email_verified", "last_login", "created_at")
    list_filter = ("role", "is_staff", "is_active", "email_verified")

    # Fields to search
    search_fields = ("username", "email")

    # Order by
    ordering = ("-created_at",)

    # Field layout in edit view
    fieldsets = (
        (None, {"fields": ("username", "password")}),
        ("Personal info", {"fields": ("first_name", "last_name", "email")}),
        ("Role & Status", {"fields": ("role", "email_verified", "is_staff", "is_active", "is_superuser")}),
        ("Important dates", {"fields": ("last_login", "date_joined", "created_at", "updated_at")}),
        ("Permissions", {"fields": ("groups", "user_permissions")}),
    )

    # Fields used when adding a new user in admin
    add_fieldsets = (
        (None, {
            "classes": ("wide",),
            "fields": ("username", "email", "role", "password1", "password2", "is_staff", "is_active"),
        }),
    )
