package test

import "core:fmt"
import "core:strings"
import "core:time"
import p_str "python_string_functions"
print :: fmt.println

main :: proc() {
    print(reverse_string_03("IceCreAm")) // "AceCreIm"
    print(reverse_string_03("leetcode")) // "leotcede"

    // ---------------------------------------------------------------------------------------------------------
    iterations := 1_000
    total_time := time.Duration(0)
    
    for _ in 0 ..< iterations {
        start := time.now()
        // code to test goes here
        reverse_string_03("IceCreAm")
        reverse_string_03("leetcode")
        total_time += time.since(start)
    }
    print("Average time:", int(total_time) / iterations, "ns")
    // ---------------------------------------------------------------------------------------------------------

    free_all(context.temp_allocator)
}


// simple, 'first way I thought of' solution
// Average Time in Debug Build:      2200 ns
// Average Time in Optimized Build:  267 ns
reverse_string_00 :: proc(s: string) -> string {
    local_array := make([dynamic]rune, context.temp_allocator)

    for val in s {
        if p_str.is_vowel(val) {
            append(&local_array, val)
        }
    }

    b: strings.Builder
    strings.builder_init(&b, 0, len(s), context.temp_allocator)
    // code goes here -------------------------------------
    for val in s {
        if !p_str.is_vowel(val) {
            strings.write_rune(&b, val)
        } else {
            _rune := pop(&local_array)
            strings.write_rune(&b, _rune)
        }
    }
    // ----------------------------------------------------
    final_string := strings.to_string(b)
    
    return final_string  
}


// better solution (still working on it)
// Average Time in Debug Build:      1950 ns
// Average Time in Optimized Build:  257 ns
reverse_string_01 :: proc(s: string) -> string {
    vowels := [256]rune{} // assuming max 256 vowels
    v_idx := 0

    // First pass: collect vowels
    for val in s {
        if p_str.is_vowel(val) {
            vowels[v_idx] = val
            v_idx += 1
        }
    }

    b: strings.Builder
    strings.builder_init(&b, 0, len(s), context.temp_allocator)

    // Second pass: write characters, reversing vowels
    for val in s {
        if !p_str.is_vowel(val) {
            strings.write_rune(&b, val)
        } else {
            v_idx -= 1
            strings.write_rune(&b, vowels[v_idx])
        }
    }

    mark := []u8{104, 110, 111, 111, 65}
    val := string(mark)

    return strings.to_string(b)
}


// better solution (still working on it)
// Average Time in Debug Build:      567 ns
// Average Time in Optimized Build:  285 ns
reverse_string_02 :: proc(s: string) -> string {
    vowels := [256]u8{}
    result := make([dynamic]u8, 256, context.temp_allocator)
    idx    := 0

    // First pass: collect vowels and mark positions
    for i in 0 ..< len(s) {
        c := s[i]
        if p_str.is_vowel(c) {
            vowels[idx] = c
            result[i] = 0 // sentinel
            idx += 1
        } else {
            result[i] = c
        }
    }

    // Second pass: reverse vowels into marked positions
    idx -= 1
    for i in 0 ..< len(s) {
        if result[i] == 0 {
            result[i] = vowels[idx]
            idx -= 1
        }
    }

    return string(result[:len(s)])
}

// better, more efficient solution
// Average Time in Debug Build:      339 ns
// Average Time in Optimized Build:  63 ns
reverse_string_03 :: proc(s: string) -> string {
    result := make([dynamic]u8, len(s), context.temp_allocator)
    copy(result[:], s)

    left  := 0
    right := len(s) - 1

    for (left <= right) {
        if !p_str.is_vowel(result[left]) {
            left += 1
        } else if !p_str.is_vowel(result[right]) {
            right -= 1
        } else {
            result[left], result[right] = result[right], result[left]
            left += 1
            right -= 1
        }
    }
    return string(result[:])
}

