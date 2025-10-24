<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';
export interface PropertySummaryProps {
        propertyId: string;
}

const props = defineProps<PropertySummaryProps>();

const { data: property, pending, error, refresh } = await useAsyncData(
        `property-${props.propertyId}`,
        () =>
                useDirectus(
                        readItem('properties', props.propertyId, {
                                fields: [
                                        '*',
                                        {
                                                property_media: ['id', 'file', 'caption', 'is_primary', 'sort'],
                                        },
                                        {
                                                property_documents: ['id', 'doc_type', 'status', 'issued_at', 'expires_at', 'file'],
                                        },
                                        {
                                                property_services: ['id', 'service_kind', 'account_ref', 'provider', 'notes'],
                                        },
                                        {
                                                property_amenities: [
                                                        'id',
                                                        {
                                                                amenity_id: ['id', 'name', 'category', 'icon'],
                                                        },
                                                ],
                                        },
                                ],
                        }),
                ),
);

const gallery = computed(() => property.value?.property_media ?? []);
const amenities = computed(() =>
        (property.value?.property_amenities ?? []).map((entry: any) => entry.amenity_id).filter(Boolean),
);
</script>

<template>
        <div class="space-y-6">
                <div class="flex items-center justify-between">
                        <div>
                                <TypographyTitle class="text-2xl">{{ property?.title }}</TypographyTitle>
                                <p class="text-sm text-gray-500">{{ property?.address }} · {{ property?.city }}</p>
                        </div>
                        <div class="flex items-center gap-2">
                                <UBadge variant="soft" size="sm" class="uppercase">{{ property?.status }}</UBadge>
                                <UBadge variant="soft" size="sm" class="uppercase">{{ property?.business_class }}</UBadge>
                                <UButton size="sm" icon="i-heroicons-arrow-path" :loading="pending" @click="refresh">Actualizar</UButton>
                        </div>
                </div>
                <div v-if="error" class="p-3 text-sm text-red-600 bg-red-50 rounded-card dark:bg-red-900/30 dark:text-red-200">
                        {{ error.message }}
                </div>
                <div v-else class="space-y-8">
                        <div v-if="gallery.length" class="grid gap-3 md:grid-cols-3">
                                <NuxtImg
                                        v-for="media in gallery"
                                        :key="media.id"
                                        provider="directus"
                                        :src="media.file"
                                        class="object-cover w-full h-48 rounded-card"
                                        :alt="media.caption ?? property?.title"
                                />
                        </div>
                        <div class="grid gap-6 md:grid-cols-2">
                                <section class="space-y-3">
                                        <TypographyHeadline size="lg" content="Detalles" />
                                        <ul class="space-y-2 text-sm text-gray-600">
                                                <li><strong>Código:</strong> {{ property?.code ?? 'N/D' }}</li>
                                                <li><strong>Área:</strong> {{ property?.area_m2 ?? 'N/D' }} m²</li>
                                                <li><strong>Dormitorios:</strong> {{ property?.bedrooms ?? 'N/D' }}</li>
                                                <li><strong>Baños:</strong> {{ property?.bathrooms ?? 'N/D' }}</li>
                                                <li><strong>Parqueaderos:</strong> {{ property?.parking ?? 'N/D' }}</li>
                                                <li><strong>Estrato:</strong> {{ property?.estrato ?? 'N/D' }}</li>
                                        </ul>
                                </section>
                                <section class="space-y-3">
                                        <TypographyHeadline size="lg" content="Precios" />
                                        <ul class="space-y-2 text-sm text-gray-600">
                                                <li><strong>Arriendo:</strong> {{ property?.rent_price ? formatCurrency(property?.rent_price) : 'N/D' }}</li>
                                                <li><strong>Venta:</strong> {{ property?.sale_price ? formatCurrency(property?.sale_price) : 'N/D' }}</li>
                                                <li><strong>Disponible desde:</strong> {{ property?.available_from ?? 'N/D' }}</li>
                                        </ul>
                                </section>
                        </div>
                        <section v-if="amenities.length" class="space-y-3">
                                <TypographyHeadline size="lg" content="Amenidades" />
                                <div class="flex flex-wrap gap-2">
                                        <UBadge
                                                v-for="amenity in amenities"
                                                :key="amenity.id"
                                                variant="subtle"
                                                class="capitalize"
                                        >
                                                <UIcon v-if="amenity.icon" :name="amenity.icon" class="w-4 h-4 mr-1" />
                                                {{ amenity.name }}
                                        </UBadge>
                                </div>
                        </section>
                        <section v-if="property?.property_documents?.length" class="space-y-3">
                                <TypographyHeadline size="lg" content="Documentos" />
                                <UTable
                                        :rows="property?.property_documents"
                                        :columns="[
                                                { key: 'doc_type', label: 'Tipo' },
                                                { key: 'status', label: 'Estado' },
                                                { key: 'issued_at', label: 'Emisión' },
                                                { key: 'expires_at', label: 'Vencimiento' },
                                                { key: 'file', label: 'Archivo' },
                                        ]"
                                >
                                        <template #doc_type-data="{ row }">
                                                <span class="capitalize">{{ row.doc_type }}</span>
                                        </template>
                                        <template #status-data="{ row }">
                                                <UBadge size="xs" variant="soft" class="uppercase">{{ row.status }}</UBadge>
                                        </template>
                                        <template #file-data="{ row }">
                                                <NuxtLink v-if="row.file" :href="`/api/files/${row.file}`" target="_blank" class="text-primary-600">
                                                        Descargar
                                                </NuxtLink>
                                                <span v-else class="text-gray-400">N/A</span>
                                        </template>
                                </UTable>
                        </section>
                </div>
        </div>
</template>
