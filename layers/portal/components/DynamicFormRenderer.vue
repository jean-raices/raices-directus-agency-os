<script setup lang="ts">
import type { Ref } from 'vue';

const props = defineProps<{ formId: string; context?: Record<string, any> }>();

const { user } = useDirectusAuth();
const resolvedContext = computed(() => ({
        tenant_id: user.value?.tenant_id,
        contact_id: user.value?.contact_id,
        ...(props.context ?? {}),
}));

const state = reactive<Record<string, any>>({});

const {
        data: form,
        pending,
        error,
} = await useAsyncData(
        `form-${props.formId}`,
        () =>
                useDirectus(
                        readItem('forms', props.formId, {
                                fields: ['id', 'name', 'schema', 'target'],
                        }),
                ),
);

const submitError: Ref<string | null> = ref(null);
const submitSuccess = ref(false);

async function submit() {
        if (!form.value) return;
        try {
                submitError.value = null;
                await useDirectus(
                        createItem('form_responses', {
                                form_id: props.formId,
                                answers: state,
                                tenant_id: resolvedContext.value.tenant_id,
                                project_id: resolvedContext.value.project_id,
                                property_id: resolvedContext.value.property_id,
                                contact_id: resolvedContext.value.contact_id,
                                source: resolvedContext.value.source ?? 'portal',
                        }),
                );
                submitSuccess.value = true;
        } catch (err: any) {
                submitError.value = err?.message ?? 'No se pudo enviar el formulario.';
        }
}
</script>

<template>
        <div class="space-y-4">
                <div class="flex items-center justify-between">
                        <TypographyTitle class="text-lg">{{ form?.name ?? 'Formulario' }}</TypographyTitle>
                        <UBadge variant="soft" size="sm" class="uppercase">{{ form?.target }}</UBadge>
                </div>
                <div v-if="pending" class="space-y-2">
                        <USkeleton class="h-10" :ui="{ base: 'rounded-card' }" />
                        <USkeleton class="h-40" :ui="{ base: 'rounded-card' }" />
                </div>
                <div v-else>
                        <VAlert v-if="error" type="error">{{ error.message }}</VAlert>
                        <VAlert v-else-if="submitSuccess" type="success">¡Gracias! Recibimos tu información.</VAlert>
                        <VAlert v-else-if="submitError" type="error">{{ submitError }}</VAlert>
                        <FormCustom
                                v-if="form && !submitSuccess"
                                :schema="form.schema"
                                :state="state"
                                class="grid gap-6 md:grid-cols-6"
                                :on-submit="submit"
                        />
                </div>
        </div>
</template>
