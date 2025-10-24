<script setup lang="ts">
import { formatCurrency } from '~/utils/currency';
const route = useRoute();
const dealId = route.params.id as string;

const { data: deal, pending, error, refresh } = await useAsyncData(
        `deal-${dealId}`,
        () =>
                useDirectus(
                        readItem('projects', dealId, {
                                fields: [
                                        '*',
                                        {
                                                primary_property_id: ['id', 'title', 'code'],
                                        },
                                        {
                                                primary_contact_id: ['id', 'first_name', 'last_name', 'email', 'phone'],
                                        },
                                        {
                                                stage_id: ['id', 'name', 'color'],
                                        },
                                ],
                        }),
                ),
);

const { data: stageHistory } = await useAsyncData(
        `deal-history-${dealId}`,
        () =>
                useDirectus(
                        readItems('deal_stage_history', {
                                fields: [
                                        'id',
                                        'changed_at',
                                        'notes',
                                        {
                                                to_stage_id: ['id', 'name', 'color'],
                                        },
                                        {
                                                from_stage_id: ['id', 'name', 'color'],
                                        },
                                ],
                                filter: { project_id: { _eq: dealId } },
                                sort: ['-changed_at'],
                        }),
                ),
);
</script>

<template>
        <div>
                <PortalPageHeader
                        :title="deal?.name ?? 'Deal'"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Deals', href: '/portal/deals' },
                                { title: deal?.name ?? 'Detalle' },
                        ]"
                >
                        <template #actions>
                                <UButton icon="i-heroicons-arrow-path" size="sm" :loading="pending" @click="refresh">Refrescar</UButton>
                        </template>
                </PortalPageHeader>

                <VAlert v-if="error" type="error" class="mt-4">{{ error.message }}</VAlert>

                <div v-else class="grid gap-6 mt-6 lg:grid-cols-3">
                        <UCard class="lg:col-span-2">
                                <template #header>
                                        <div class="flex flex-wrap items-center justify-between gap-3">
                                                <div>
                                                        <TypographyTitle class="text-xl">Resumen</TypographyTitle>
                                                        <p class="text-sm text-gray-500">
                                                                {{ deal?.kind }} · {{ deal?.status }} · {{ deal?.stage_id?.name }}
                                                        </p>
                                                </div>
                                                <div class="flex flex-wrap gap-2">
                                                        <UBadge variant="soft" size="sm">Prob. {{ deal?.probability ?? 0 }}%</UBadge>
                                                        <UBadge variant="soft" size="sm">{{ deal?.currency ?? 'COP' }}</UBadge>
                                                </div>
                                        </div>
                                </template>
                                <dl class="grid grid-cols-2 gap-4 text-sm">
                                        <div>
                                                <dt class="text-gray-500">Monto</dt>
                                                <dd class="text-lg font-semibold">{{
                                                        deal?.amount
                                                                ? formatCurrency(deal?.amount, {
                                                                          currency: deal?.currency ?? 'USD',
                                                                          locale: 'es-CO',
                                                                  })
                                                                : 'N/D'
                                                }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Fuente</dt>
                                                <dd class="font-medium">{{ deal?.source ?? 'N/D' }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Apertura</dt>
                                                <dd>{{ deal?.opened_at ?? 'N/D' }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Cierre</dt>
                                                <dd>{{ deal?.closed_at ?? 'N/D' }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Riesgo Legal</dt>
                                                <dd class="capitalize">{{ deal?.risk_legal ?? 'N/D' }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Riesgo Técnico</dt>
                                                <dd class="capitalize">{{ deal?.risk_technical ?? 'N/D' }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Riesgo Comercial</dt>
                                                <dd class="capitalize">{{ deal?.risk_commercial ?? 'N/D' }}</dd>
                                        </div>
                                        <div>
                                                <dt class="text-gray-500">Contacto principal</dt>
                                                <dd>
                                                        <div v-if="deal?.primary_contact_id" class="space-y-1">
                                                                <p class="font-semibold">
                                                                        {{ deal?.primary_contact_id?.first_name }} {{ deal?.primary_contact_id?.last_name }}
                                                                </p>
                                                                <p class="text-xs text-gray-500">{{ deal?.primary_contact_id?.email }}</p>
                                                        </div>
                                                        <span v-else class="text-gray-400">Sin contacto</span>
                                                </dd>
                                        </div>
                                </dl>
                        </UCard>
                        <UCard>
                                <template #header>
                                        <TypographyTitle class="text-xl">Historial de etapas</TypographyTitle>
                                </template>
                                <ul class="space-y-3 text-sm">
                                        <li
                                                v-for="entry in stageHistory"
                                                :key="entry.id"
                                                class="flex items-start justify-between gap-2"
                                        >
                                                <div>
                                                        <p class="font-semibold">{{ entry.to_stage_id?.name ?? 'Cambio' }}</p>
                                                        <p class="text-xs text-gray-500">{{ entry.changed_at }}</p>
                                                </div>
                                                <p class="text-xs text-gray-500 max-w-[12rem] text-right">{{ entry.notes ?? '' }}</p>
                                        </li>
                                        <li v-if="!stageHistory?.length" class="text-xs text-gray-500">Sin movimientos registrados.</li>
                                </ul>
                        </UCard>
                        <UCard v-if="deal?.primary_property_id" class="lg:col-span-3">
                                <template #header>
                                        <TypographyTitle class="text-xl">Propiedad principal</TypographyTitle>
                                </template>
                                <PropertySummary :property-id="deal.primary_property_id.id" />
                        </UCard>
                        <UCard class="lg:col-span-3">
                                <template #header>
                                        <TypographyTitle class="text-xl">Comisiones</TypographyTitle>
                                </template>
                                <PartnerCommissionsTable :project-id="dealId">
                                        <template #actions>
                                                <span class="text-xs text-gray-500">Se muestran comisiones vinculadas al negocio.</span>
                                        </template>
                                </PartnerCommissionsTable>
                        </UCard>
                </div>
        </div>
</template>
