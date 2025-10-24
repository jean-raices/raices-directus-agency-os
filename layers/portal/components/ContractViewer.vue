<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';

export interface ContractViewerProps {
        contractId: string;
}

const props = defineProps<ContractViewerProps>();

const { data: contract, pending, error, refresh } = await useAsyncData(
        `contract-${props.contractId}`,
        () =>
                useDirectus(
                        readItem('contracts', props.contractId, {
                                fields: [
                                        '*',
                                        {
                                                contract_parties: [
                                                        'id',
                                                        'role',
                                                        'ownership_pct',
                                                        'notes',
                                                        {
                                                                contact_id: ['id', 'first_name', 'last_name', 'email', 'phone'],
                                                        },
                                                        {
                                                                organization_id: ['id', 'name', 'email'],
                                                        },
                                                ],
                                        },
                                        {
                                                project_id: ['id', 'name', 'kind', 'status'],
                                        },
                                        {
                                                property_id: ['id', 'title', 'code'],
                                        },
                                ],
                        }),
                ),
);
</script>

<template>
        <div class="space-y-6">
                <div class="flex items-center justify-between">
                        <div>
                                <TypographyTitle class="text-2xl">{{ contract?.type }} · {{ contract?.status }}</TypographyTitle>
                                <p class="text-sm text-gray-500">
                                        {{ contract?.project_id?.name ?? 'Negocio sin asignar' }}
                                        <span v-if="contract?.property_id"> · {{ contract?.property_id?.title }}</span>
                                </p>
                        </div>
                        <div class="flex items-center gap-2">
                                <UButton size="sm" icon="i-heroicons-arrow-path" :loading="pending" @click="refresh">Actualizar</UButton>
                                <UButton
                                        v-if="contract?.extras?.document_url"
                                        size="sm"
                                        icon="material-symbols:picture-as-pdf-outline"
                                        :href="contract?.extras?.document_url"
                                        target="_blank"
                                >
                                        Descargar PDF
                                </UButton>
                        </div>
                </div>
                <div v-if="error" class="p-3 text-sm text-red-600 bg-red-50 rounded-card dark:bg-red-900/30 dark:text-red-200">
                        {{ error.message }}
                </div>
                <div v-else class="grid gap-6 md:grid-cols-2">
                        <section class="space-y-3">
                                <TypographyHeadline size="lg" content="Términos" />
                                <ul class="space-y-2 text-sm text-gray-600">
                                        <li><strong>Inicio:</strong> {{ contract?.start_date ?? 'N/D' }}</li>
                                        <li><strong>Fin:</strong> {{ contract?.end_date ?? 'N/D' }}</li>
                                        <li><strong>Renovación automática:</strong> {{ contract?.auto_renew ? 'Sí' : 'No' }}</li>
                                        <li><strong>Exclusivo:</strong> {{ contract?.exclusive ? 'Sí' : 'No' }}</li>
                                </ul>
                        </section>
                        <section class="space-y-3">
                                <TypographyHeadline size="lg" content="Montos" />
                                <ul class="space-y-2 text-sm text-gray-600">
                                        <li><strong>Canon:</strong> {{ contract?.rent_amount ? formatCurrency(contract?.rent_amount) : 'N/D' }}</li>
                                        <li><strong>Venta:</strong> {{ contract?.sale_amount ? formatCurrency(contract?.sale_amount) : 'N/D' }}</li>
                                        <li><strong>Admin fee:</strong> {{ contract?.admin_fee_pct ?? 0 }}%</li>
                                        <li><strong>Garantía:</strong> {{ contract?.guarantee_pct ?? 0 }}%</li>
                                        <li><strong>Fianza digital:</strong> {{ contract?.digital_bond_pct ?? 0 }}%</li>
                                </ul>
                        </section>
                        <section class="md:col-span-2 space-y-3">
                                <TypographyHeadline size="lg" content="Partes" />
                                <UTable
                                        :rows="contract?.contract_parties ?? []"
                                        :columns="[
                                                { key: 'role', label: 'Rol' },
                                                { key: 'contact', label: 'Contacto' },
                                                { key: 'organization', label: 'Organización' },
                                                { key: 'ownership_pct', label: '%' },
                                                { key: 'notes', label: 'Notas' },
                                        ]"
                                >
                                        <template #role-data="{ row }">
                                                <span class="capitalize">{{ row.role }}</span>
                                        </template>
                                        <template #contact-data="{ row }">
                                                <div v-if="row.contact_id" class="space-y-1">
                                                        <p class="text-sm font-medium">
                                                                {{ row.contact_id.first_name }} {{ row.contact_id.last_name }}
                                                        </p>
                                                        <p class="text-xs text-gray-500">{{ row.contact_id.email }}</p>
                                                </div>
                                                <span v-else class="text-gray-400">N/A</span>
                                        </template>
                                        <template #organization-data="{ row }">
                                                <div v-if="row.organization_id" class="space-y-1">
                                                        <p class="text-sm font-medium">{{ row.organization_id.name }}</p>
                                                        <p class="text-xs text-gray-500">{{ row.organization_id.email }}</p>
                                                </div>
                                                <span v-else class="text-gray-400">N/A</span>
                                        </template>
                                </UTable>
                        </section>
                </div>
        </div>
</template>
