from django.urls import include, path
from django.views.generic import TemplateView
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView

urlpatterns = [
    # сторінки front-end, дані на них підвантажує JS через API
    path("", TemplateView.as_view(template_name="equipment_list.html"), name="equipment-list"),
    path("equipment/<int:pk>", TemplateView.as_view(template_name="equipment_detail.html"), name="equipment-detail"),
    path("orders", TemplateView.as_view(template_name="orders.html"), name="orders"),
    path("employees", TemplateView.as_view(template_name="employees.html"), name="employees"),
    # документація API (Swagger)
    path("api/schema", SpectacularAPIView.as_view(), name="schema"),
    path("api/docs", SpectacularSwaggerView.as_view(url_name="schema"), name="swagger"),
    path("api/", include("api.urls")),
]
