<script setup lang="ts">
const { path, params } = useRoute();

const {
        data: deal,
        pending,
        error,
} = await useAsyncData(Math.random().toString(36).substring(2, 15), () =>
        useDirectus(
                readItem('deals', params.id as string, {
                        fields: [
                                'id',
                                'name',
                                'kind',
                                'status',
                                'amount',
                                'currency',
                                'opened_at',
                                'closed_at',
                                { stage_id: ['name', 'color'] },
                                { pipeline_def_id: ['name'] },
                                { property_id: ['name'] },
                        ],
                }),
        ),
);

const tabs = [
        {
                name: 'Overview',
                href: `/portal/deals/${params.id}`,
        },
        {
                name: 'Tasks',
                href: `/portal/deals/${params.id}/tasks`,
        },
        {
                name: 'Conversations',
                href: `/portal/deals/${params.id}/conversations`,
        },
        {
                name: 'Files',
                href: `/portal/deals/${params.id}/files`,
        },
        {
                name: 'Billing',
                href: `/portal/deals/${params.id}/billing`,
        },
];
</script>
<template>
	<div class="space-y-6">
		<PortalPageHeader
                        :title="deal?.name"
                        :breadcrumbs="[
                                {
                                        title: 'Portal',
                                        href: '/portal',
                                },
                                {
                                        title: 'Deals',
                                        href: '/portal/deals',
                                },
                        ]"
                >
                        <template #center></template>
                        <template #actions>
                                <div class="flex items-center gap-6">
                                        <div class="flex flex-col">
                                                <VText class="font-semibold" size="xs" text-color="light">Stage</VText>
                                                <UBadge
                                                        v-if="deal?.stage_id && typeof deal.stage_id === 'object'"
                                                        size="sm"
                                                        variant="solid"
                                                        :style="deal.stage_id.color ? { backgroundColor: deal.stage_id.color } : undefined"
                                                >
                                                        {{ deal.stage_id.name }}
                                                </UBadge>
                                        </div>
                                        <div class="flex flex-col">
                                                <VText class="font-semibold" size="xs" text-color="light">Value</VText>
                                                <VText size="sm">
                                                        {{ new Intl.NumberFormat('es-CO', { style: 'currency', currency: (deal?.currency as string) ?? 'COP', maximumFractionDigits: 0 }).format(deal?.amount ?? 0) }}
                                                </VText>
                                        </div>
                                </div>
                        </template>
                </PortalPageHeader>

                <main class="relative">
                        <!-- Tabs -->
			<VHorizontalNavigation :items="tabs" />
			<NuxtPage />
		</main>
	</div>
</template>
