<script setup lang="ts">
const { data: partners, pending, error } = await useAsyncData(
        'portal-partners',
        () =>
                useDirectus(
                        readItems('partners', {
                                fields: ['id', 'display_name', 'type', 'bank_info', 'default_terms', 'extras'],
                                sort: ['display_name'],
                        }),
                ),
);

const selectedPartnerId = ref<string | null>(null);

watchEffect(() => {
        if (!selectedPartnerId.value && partners.value?.length) {
                selectedPartnerId.value = partners.value[0].id;
        }
});

const selectedPartner = computed(() => partners.value?.find((partner) => partner.id === selectedPartnerId.value));
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Socios"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Partners' },
                        ]"
                />
                <div class="grid gap-6 mt-6 lg:grid-cols-3">
                        <UCard class="lg:col-span-1">
                                <template #header>
                                        <TypographyTitle class="text-xl">Listado</TypographyTitle>
                                </template>
                                <VAlert v-if="error" type="error">{{ error.message }}</VAlert>
                                <ul v-else class="space-y-2">
                                        <li
                                                v-for="partner in partners"
                                                :key="partner.id"
                                                :class="[
                                                        'flex items-center justify-between gap-2 p-3 border rounded-card cursor-pointer transition',
                                                        partner.id === selectedPartnerId
                                                                ? 'border-primary bg-primary/5 text-primary-700'
                                                                : 'border-gray-200 dark:border-gray-800 hover:border-primary/50',
                                                ]"
                                                @click="selectedPartnerId = partner.id"
                                        >
                                                <div>
                                                        <p class="text-sm font-semibold">{{ partner.display_name }}</p>
                                                        <p class="text-xs text-gray-500 capitalize">{{ partner.type }}</p>
                                                </div>
                                                <UIcon name="i-heroicons-chevron-right-20-solid" class="w-4 h-4" />
                                        </li>
                                        <li v-if="!partners?.length && !pending" class="text-xs text-gray-500">No hay socios configurados.</li>
                                </ul>
                        </UCard>
                        <UCard class="lg:col-span-2" :loading="pending">
                                <template #header>
                                        <div class="flex items-center justify-between">
                                                <div>
                                                        <TypographyTitle class="text-xl">{{ selectedPartner?.display_name ?? 'Detalles' }}</TypographyTitle>
                                                        <p class="text-sm text-gray-500 capitalize">{{ selectedPartner?.type ?? '' }}</p>
                                                </div>
                                        </div>
                                </template>
                                <div v-if="selectedPartner" class="space-y-4">
                                        <section>
                                                <TypographyHeadline size="md" content="Información bancaria" />
                                                <pre class="p-3 text-xs text-gray-600 bg-gray-50 rounded-card dark:bg-gray-950 dark:text-gray-300">{{
                                                        JSON.stringify(selectedPartner.bank_info ?? {}, null, 2)
                                                }}</pre>
                                        </section>
                                        <section>
                                                <TypographyHeadline size="md" content="Términos" />
                                                <pre class="p-3 text-xs text-gray-600 bg-gray-50 rounded-card dark:bg-gray-950 dark:text-gray-300">{{
                                                        JSON.stringify(selectedPartner.default_terms ?? {}, null, 2)
                                                }}</pre>
                                        </section>
                                        <PartnerCommissionsTable :partner-id="selectedPartner.id">
                                                <template #actions>
                                                        <span class="text-xs text-gray-500">Filtrando comisiones del socio.</span>
                                                </template>
                                        </PartnerCommissionsTable>
                                </div>
                                <p v-else class="text-xs text-gray-500">Selecciona un socio para ver detalles.</p>
                        </UCard>
                </div>
        </div>
</template>
