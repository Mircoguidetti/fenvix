module b3(input cc, en, output logic [7:0] o); typedef struct packed {logic x, y;} s_t; s_t s; always_latch if (!en) s = {cc, ~cc}; wire g = en & s.y; always_ff @(negedge g) o <= o + 1; endmodule
