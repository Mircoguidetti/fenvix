typedef enum logic [1:0] {A0, A1, A2, A3} en_t;
module enum_loop (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] s [4]; always_comb begin y = 0; for (en_t k = k.first(); ; k = k.next()) begin y += d >> k; if (k == k.last()) break; end end
endmodule
