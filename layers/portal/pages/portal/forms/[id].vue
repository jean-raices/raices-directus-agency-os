<script setup lang="ts">
const route = useRoute();
const formId = route.params.id as string;
</script>

<template>
        <div>
                <PortalPageHeader
                        title="Formulario"
                        :breadcrumbs="[
                                { title: 'Portal', href: '/portal' },
                                { title: 'Forms', href: '/portal/forms' },
                                { title: formId },
                        ]"
                />
                <UCard class="mt-6">
                        <DynamicFormRenderer :form-id="formId" />
                </UCard>
        </div>
</template>
