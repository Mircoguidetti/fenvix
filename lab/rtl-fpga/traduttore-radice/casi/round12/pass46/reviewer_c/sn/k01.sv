module k01(input clk, input [7:0] d, input [1:0] s, output logic [7:0] q); // unpacked struct array register
typedef struct { logic [7:0] a; logic v; } u_t; u_t r [4]; always_ff @(posedge clk) begin r[s].a <= d; r[s].v <= ^d; q <= r[~s].v ? r[~s].a : 0; end endmodule
