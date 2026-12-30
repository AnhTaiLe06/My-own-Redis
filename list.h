#pragma once

#include <stddef.h>

struct DList {
    DList *prev = NULL;
    DList *next = NULL;
};

inline void DList_init(DList *node) {
    node->prev = node->next = node;
}

inline bool DList_empty(DList *node) {
    return node->next == node;
}

inline void DList_detach(DList *node) {
    DList *prev = node->prev;
    DList *next = node->next;
    prev->next = next;
    next->prev = prev;
}

inline void DList_insert_before(DList *target, DList *node) {
    DList *prev = target->prev;
    prev->next = node;
    node->prev = prev;
    node->next = target;
    target->prev = node;
}
