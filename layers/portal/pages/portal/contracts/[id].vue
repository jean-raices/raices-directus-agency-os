<script setup lang="ts">
const route = useRoute();
const contractId = route.params.id as string;
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Contrato"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Contracts', href: '/portal/contracts' },
                                { title: contractId },
                        ]"
                />
                <UCard class="mt-6">
                        <ContractViewer :contract-id="contractId" />
                </UCard>
        </div>
</template>
