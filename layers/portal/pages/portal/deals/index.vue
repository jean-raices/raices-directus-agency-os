<script setup lang="ts">
import type { OsDeal } from '~/types';

const { path } = useRoute();

const { data: deals, error } = await useAsyncData(
        path,
        () =>
                useDirectus(
                        readItems('deals', {
                                fields: [
                                        'id',
                                        'name',
                                        'kind',
                                        'status',
                                        'amount',
                                        'currency',
                                        'opened_at',
                                        'closed_at',
                                        { stage_id: ['id', 'name', 'color'] },
                                        { pipeline_def_id: ['id', 'name'] },
                                ],
                                sort: ['-date_created'],
                        }),
                ),
        {},
);

if (error) {
        console.error(error);
}

const columns = [
        { key: 'name', label: 'Deal' },
        { key: 'kind', label: 'Journey' },
        { key: 'stage', label: 'Stage' },
        { key: 'amount', label: 'Value' },
        { key: 'opened_at', label: 'Opened' },
        { key: 'actions' },
];

const dealsShown = computed(() => {
        if (!deals.value) {
                return [];
        }

        return (deals.value as OsDeal[]).map((deal) => ({
                id: deal.id,
                name: deal.name,
                kind: deal.kind,
                stage: deal.stage_id && typeof deal.stage_id === 'object' ? deal.stage_id.name : null,
                stageColor: deal.stage_id && typeof deal.stage_id === 'object' ? deal.stage_id.color : null,
                pipeline: deal.pipeline_def_id && typeof deal.pipeline_def_id === 'object' ? deal.pipeline_def_id.name : null,
                amount: deal.amount,
                currency: deal.currency,
                opened_at: deal.opened_at,
        }));
});

const formatAmount = (amount?: number | null, currency?: string | null) => {
        if (!amount) {
                return '—';
        }

        return new Intl.NumberFormat('es-CO', {
                style: 'currency',
                currency: currency ?? 'COP',
                maximumFractionDigits: 0,
        }).format(amount);
};
</script>
<template>
        <div>
                <PortalPageHeader
                        title="Deals"
                        :breadcrumbs="[
                                {
                                        title: 'Portal',
                                        href: '/portal',
                                },
                                {
                                        title: 'Deals',
                                },
                        ]"
                />
                <UCard class="mt-6">
                        <template #header>
                                <div class="flex items-center justify-between">
                                        <VText size="sm" text-color="light">
                                                Seguimiento de oportunidades inmobiliarias activas.
                                        </VText>
                                </div>
                        </template>
                        <UTable :columns="columns" :rows="dealsShown" column-attribute="label">
                                <template #name-data="{ row }">
                                        <div class="flex flex-col gap-0.5">
                                                <UButton variant="link" :to="`/portal/deals/${row.id}`" size="xl" :padded="false">
                                                        {{ row.name }}
                                                </UButton>
                                                <VText size="xs" text-color="light">{{ row.pipeline }}</VText>
                                        </div>
                                </template>
                                <template #kind-data="{ row }">
                                        <UBadge size="sm" variant="subtle" color="primary">{{ row.kind }}</UBadge>
                                </template>
                                <template #stage-data="{ row }">
                                        <UBadge
                                                v-if="row.stage"
                                                size="sm"
                                                variant="solid"
                                                :style="row.stageColor ? { backgroundColor: row.stageColor } : undefined"
                                        >
                                                {{ row.stage }}
                                        </UBadge>
                                        <span v-else>—</span>
                                </template>
                                <template #amount-data="{ row }">
                                        <VText size="sm">{{ formatAmount(row.amount, row.currency) }}</VText>
                                </template>
                                <template #opened_at-data="{ row }">
                                        <VText size="xs">{{ getFriendlyDate(row.opened_at) }}</VText>
                                        <VText size="xs" text-color="light">{{ getRelativeTime(row.opened_at) }}</VText>
                                </template>
                                <template #actions-data="{ row }">
                                        <UButton
                                                :to="`/portal/deals/${row.id}`"
                                                color="primary"
                                                variant="outline"
                                                icon="i-heroicons-arrow-right"
                                        />
                                </template>
                        </UTable>
                </UCard>
        </div>
</template>
