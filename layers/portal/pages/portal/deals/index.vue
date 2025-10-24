<script setup lang="ts">
const tabs = [
        {
                label: 'Captación',
                value: 'captacion',
                pipelineId: '2ac85345-7708-4c77-9d57-5bfb9ad1fc1f',
        },
        {
                label: 'Colocación · Renta',
                value: 'colocacion',
                pipelineId: 'c4c2b54c-0c17-4bdf-8dde-5c14f9cd9737',
        },
        {
                label: 'Colocación · Venta',
                value: 'venta',
                pipelineId: '95fa6fa2-b65f-4f10-a198-b55a158efb36',
        },
        {
                label: 'Servicios',
                value: 'servicio',
                pipelineId: '4c63b520-a538-4f23-8b38-daf2dd9228b7',
        },
];

const activeValue = ref(tabs[0].value);
const activeTab = computed(() => tabs.find((tab) => tab.value === activeValue.value) ?? tabs[0]);
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Deals / Opportunities"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Deals' },
                        ]"
                />
                <UCard class="mt-6">
                        <template #header>
                                <UTabs v-model="activeValue" :items="tabs" class="w-full">
                                        <template #default="{ item }">
                                                <div class="flex flex-col">
                                                        <span class="text-sm font-semibold">{{ item.label }}</span>
                                                </div>
                                        </template>
                                </UTabs>
                        </template>
                        <DealsBoard :pipeline-id="activeTab.pipelineId" :kind="activeTab.value" :title="activeTab.label" />
                </UCard>
        </div>
</template>
