<script setup lang="ts">
const { data: forms, pending, error } = await useAsyncData(
        'portal-forms',
        () =>
                useDirectus(
                        readItems('forms', {
                                fields: ['id', 'name', 'target', 'active'],
                                sort: ['name'],
                        }),
                ),
);
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Formularios"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Forms' },
                        ]"
                />
                <UCard class="mt-6">
                        <template #header>
                                <p class="text-sm text-gray-500">{{ forms?.length ?? 0 }} formularios disponibles</p>
                        </template>
                        <VAlert v-if="error" type="error">{{ error.message }}</VAlert>
                        <UTable
                                v-else
                                :rows="forms ?? []"
                                :loading="pending"
                                :columns="[
                                        { key: 'name', label: 'Nombre' },
                                        { key: 'target', label: 'Destino' },
                                        { key: 'active', label: 'Estado' },
                                        { key: 'actions', label: '' },
                                ]"
                        >
                                <template #name-data="{ row }">
                                        <NuxtLink :to="`/portal/forms/${row.id}`" class="text-primary-600">{{ row.name }}</NuxtLink>
                                </template>
                                <template #target-data="{ row }">
                                        <span class="capitalize">{{ row.target }}</span>
                                </template>
                                <template #active-data="{ row }">
                                        <UBadge :color="row.active ? 'green' : 'gray'" variant="soft" size="xs">
                                                {{ row.active ? 'Activo' : 'Inactivo' }}
                                        </UBadge>
                                </template>
                                <template #actions-data="{ row }">
                                        <UButton :to="`/portal/forms/${row.id}`" size="sm" variant="ghost" icon="i-heroicons-arrow-right" />
                                </template>
                        </UTable>
                </UCard>
        </div>
</template>
