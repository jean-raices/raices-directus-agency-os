<script setup lang="ts">
import type { OsDeal, VisitRecord } from '~/types';

const { params } = useRoute();

const {
        data: deal,
        pending,
        error,
} = await useAsyncData(`/portal/deals/${params.id}-overview`, () =>
        useDirectus(
                readItem('deals', params.id as string, {
                        fields: [
                                'id',
                                'name',
                                'kind',
                                'status',
                                'opened_at',
                                'closed_at',
                                'extras',
                                { property_id: ['id', 'name', 'address', 'virtual_tour_url'] },
                                { contact_id: ['id', 'first_name', 'last_name', 'email', 'phone'] },
                                {
                                        visit_records: ['id', 'visit_date', 'outcome', 'notes'],
                                        activities: ['id', 'activity_type', 'activity_notes', 'date_created'],
                                },
                        ],
                        deep: {
                                visit_records: { _sort: ['-visit_date'] },
                                activities: { _sort: ['-date_created'] },
                        },
                }),
        ),
);

const visitTimeline = computed(() => {
        const dealData = unref(deal as OsDeal);
        if (!dealData?.visit_records) return [];

        const items = (dealData.visit_records as VisitRecord[])
                .filter((record): record is VisitRecord => typeof record !== 'string')
                .sort((a, b) => new Date(a.visit_date as string).getTime() - new Date(b.visit_date as string).getTime());

        return items.map((record) => ({
                isComplete: record.outcome === 'completed' || record.outcome === 'closed',
                isCurrent: record.outcome === 'scheduled',
                icon: 'heroicons:map-pin',
                name: record.outcome ?? 'Visita',
                status: record.notes,
                date: record.visit_date,
        }));
});

const primaryContact = computed(() => {
        const dealData = unref(deal as OsDeal);
        return typeof dealData?.contact_id === 'object' ? dealData.contact_id : null;
});

const property = computed(() => {
        const dealData = unref(deal as OsDeal);
        return typeof dealData?.property_id === 'object' ? dealData.property_id : null;
});
</script>
<template>
        <div id="overview" class="grid lg:grid-cols-2">
                <UCard class="mt-6 space-y-4 lg:col-span-2">
                        <TypographyHeadline content="Visit Timeline" size="xs" />
                        <PortalProjectMilestones :steps="visitTimeline as any" empty-text="Sin visitas registradas" />
                </UCard>
                <section class="px-4 py-3 mt-8 space-y-4">
                        <TypographyHeadline content="Resumen" size="xs" />
                        <div class="space-y-2 text-sm">
                                <div class="flex items-center gap-3">
                                        <VLabel label="Tipo" />
                                        <UBadge size="sm" variant="outline" color="primary">{{ (deal as OsDeal)?.kind }}</UBadge>
                                </div>
                                <div class="flex items-center gap-3">
                                        <VLabel label="Estado" />
                                        <UBadge size="sm" variant="subtle" color="primary">{{ (deal as OsDeal)?.status }}</UBadge>
                                </div>
                                <div class="flex items-center gap-3">
                                        <VLabel label="Apertura" />
                                        <DateDisplay :date="(deal as OsDeal)?.opened_at" size="xs" />
                                </div>
                                <div class="flex items-center gap-3">
                                        <VLabel label="Cierre" />
                                        <DateDisplay :date="(deal as OsDeal)?.closed_at" size="xs" />
                                </div>
                        </div>
                </section>
                <UCard class="mt-8">
                        <TypographyHeadline content="Activo" size="xs" />
                        <div class="space-y-3">
                                <p class="text-sm font-bold">{{ property?.name ?? 'Sin propiedad asignada' }}</p>
                                <VText size="sm" text-color="light">{{ property?.address }}</VText>
                                <UButton
                                        v-if="property?.virtual_tour_url"
                                        :to="property.virtual_tour_url"
                                        target="_blank"
                                        variant="ghost"
                                        icon="i-heroicons-arrow-top-right-on-square"
                                >
                                        Tour Virtual
                                </UButton>
                        </div>
                </UCard>
                <UCard class="mt-8">
                        <TypographyHeadline content="Contacto" size="xs" />
                        <div v-if="primaryContact" class="space-y-2">
                                <p class="text-sm font-semibold">{{ primaryContact.first_name }} {{ primaryContact.last_name }}</p>
                                <VText size="sm" text-color="light">{{ primaryContact.email }}</VText>
                                <VText size="sm" text-color="light">{{ primaryContact.phone }}</VText>
                        </div>
                        <VText v-else size="sm" text-color="light">No hay contacto asignado.</VText>
                </UCard>
                <div class="px-4 py-3 mt-12 lg:col-span-2">
                        <TypographyHeadline content="Historial" size="xs" />
                        <PortalProjectActivity />
                </div>
        </div>
</template>
