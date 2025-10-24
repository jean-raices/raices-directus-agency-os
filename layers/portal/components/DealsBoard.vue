<script setup lang="ts">
import type { Ref } from 'vue';

import { formatCurrency } from '~/utils/currency';

export interface DealsBoardProps {
        title?: string;
        pipelineId: string;
        kind?: string;
}

const props = defineProps<DealsBoardProps>();

const {
        data: stages,
        pending: loadingStages,
        error: stageError,
        refresh: refreshStages,
}: {
        data: Ref<any[] | null>;
        pending: Ref<boolean>;
        error: Ref<Error | null>;
        refresh: () => Promise<void>;
} = await useAsyncData(
        `pipeline-${props.pipelineId}-stages`,
        () =>
                useDirectus(
                        readItems('pipeline_stages', {
                                fields: ['id', 'name', 'color', 'sort'],
                                filter: {
                                        pipeline: {
                                                _eq: props.pipelineId,
                                        },
                                },
                                sort: ['sort'],
                        }),
                ),
);

const stageIds = computed(() => stages.value?.map((stage) => stage.id) ?? []);

const {
        data: deals,
        pending: loadingDeals,
        error: dealError,
        refresh: refreshDeals,
} = await useAsyncData(
        `pipeline-${props.pipelineId}-deals-${props.kind ?? 'all'}`,
        () => {
                if (stageIds.value.length === 0) {
                        return [];
                }

                const filter: Record<string, unknown> = {
                        stage_id: {
                                _in: stageIds.value,
                        },
                };

                if (props.kind) {
                        filter.kind = { _eq: props.kind };
                }

                return useDirectus(
                        readItems('projects', {
                                fields: [
                                        'id',
                                        'name',
                                        'status',
                                        'kind',
                                        'probability',
                                        'amount',
                                        'currency',
                                        'stage_id',
                                        'primary_property_id',
                                        'primary_contact_id',
                                        'risk_legal',
                                        'risk_technical',
                                        'risk_commercial',
                                        'opened_at',
                                        'closed_at',
                                        'extras',
                                        {
                                                primary_property_id: ['id', 'code', 'title', 'business_class'],
                                        },
                                        {
                                                primary_contact_id: ['id', 'first_name', 'last_name', 'email'],
                                        },
                                ],
                                filter,
                                sort: ['-opened_at'],
                        }),
                );
        },
        {
                watch: [stageIds],
        },
);

const boardColumns = computed(() => {
        const stageLookup = new Map((stages.value ?? []).map((stage) => [stage.id, stage]));
        const grouped = new Map<string, any[]>();

        (deals.value ?? []).forEach((deal: any) => {
                const bucket = grouped.get(deal.stage_id) ?? [];
                bucket.push(deal);
                grouped.set(deal.stage_id, bucket);
        });

        return stageIds.value.map((id) => ({
                stage: stageLookup.get(id),
                items: grouped.get(id) ?? [],
        }));
});

function probabilityColor(probability?: number | null) {
        if (probability == null) return 'text-gray-400';
        if (probability >= 80) return 'text-emerald-500';
        if (probability >= 50) return 'text-amber-500';
        return 'text-rose-500';
}

async function refreshBoard() {
        await Promise.all([refreshStages(), refreshDeals()]);
}
</script>

<template>
        <div>
                <div class="flex items-center justify-between gap-4 mb-4">
                        <div>
                                <TypographyTitle class="text-lg">{{ title ?? 'Deals Pipeline' }}</TypographyTitle>
                                <p class="text-sm text-gray-500">{{ boardColumns.length }} stages • {{ deals?.length ?? 0 }} deals</p>
                        </div>
                        <UButton icon="i-heroicons-arrow-path" size="sm" :loading="loadingStages || loadingDeals" @click="refreshBoard">
                                Refresh
                        </UButton>
                </div>
                <div v-if="stageError || dealError" class="p-4 text-sm text-red-600 bg-red-50 rounded-card dark:bg-red-900/30 dark:text-red-200">
                        {{ stageError?.message ?? dealError?.message }}
                </div>
                <div v-else class="flex gap-4 overflow-x-auto">
                        <div
                                v-for="column in boardColumns"
                                :key="column.stage.id"
                                class="min-w-[18rem] flex-shrink-0 rounded-panel bg-white dark:bg-gray-900 border border-gray-200 dark:border-gray-800"
                        >
                                <header
                                        class="flex items-center justify-between px-4 py-3 border-b border-gray-200 dark:border-gray-800"
                                >
                                        <div class="flex items-center gap-2">
                                                <span
                                                        class="inline-block w-2 h-2 rounded-full"
                                                        :style="{ backgroundColor: column.stage?.color ?? '#6366f1' }"
                                                />
                                                <p class="text-sm font-semibold">{{ column.stage?.name }}</p>
                                        </div>
                                        <UBadge variant="soft" size="sm">{{ column.items.length }}</UBadge>
                                </header>
                                <div class="flex flex-col gap-3 p-4">
                                        <div
                                                v-for="deal in column.items"
                                                :key="deal.id"
                                                class="p-4 border border-gray-200 rounded-card dark:border-gray-800 bg-gray-50 dark:bg-gray-950"
                                        >
                                                <div class="flex items-start justify-between gap-2">
                                                        <h3 class="text-sm font-semibold leading-tight">{{ deal.name ?? 'Sin título' }}</h3>
                                                        <span class="text-xs font-semibold uppercase" :class="probabilityColor(deal.probability)">
                                                                {{ deal.probability ?? 0 }}%
                                                        </span>
                                                </div>
                                                <p class="text-xs text-gray-500">{{ deal.primary_property_id?.title ?? 'Propiedad sin asignar' }}</p>
                                                <div class="flex items-center justify-between mt-2 text-xs text-gray-500">
                                                        <span class="font-medium text-gray-700 dark:text-gray-200">{{
                                                                deal.amount
                                                                        ? formatCurrency(deal.amount, {
                                                                                  currency: deal.currency ?? 'USD',
                                                                                  locale: 'es-CO',
                                                                          })
                                                                        : 'Monto N/D'
                                                        }}</span>
                                                        <span class="capitalize">{{ deal.status }}</span>
                                                </div>
                                                <div class="grid grid-cols-3 gap-2 mt-3 text-[11px] text-gray-500">
                                                        <div class="flex items-center gap-1">
                                                                <UIcon name="material-symbols:gavel-outline" />
                                                                <span>{{ deal.risk_legal ?? 'N/A' }}</span>
                                                        </div>
                                                        <div class="flex items-center gap-1">
                                                                <UIcon name="material-symbols:handyman-outline" />
                                                                <span>{{ deal.risk_technical ?? 'N/A' }}</span>
                                                        </div>
                                                        <div class="flex items-center gap-1">
                                                                <UIcon name="material-symbols:trending-up" />
                                                                <span>{{ deal.risk_commercial ?? 'N/A' }}</span>
                                                        </div>
                                                </div>
                                                <NuxtLink :to="`/portal/deals/${deal.id}`" class="inline-flex items-center gap-1 mt-3 text-xs font-semibold text-primary-600">
                                                        Ver detalle
                                                        <UIcon name="i-heroicons-arrow-right-20-solid" />
                                                </NuxtLink>
                                        </div>
                                        <p v-if="!column.items.length && !loadingDeals" class="text-xs text-gray-500">No hay negocios en esta etapa.</p>
                                        <USkeleton v-if="loadingDeals" class="h-24" :ui="{ base: 'rounded-card' }" />
                                </div>
                        </div>
                </div>
        </div>
</template>
