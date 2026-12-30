module c09(input logic clk, rst_n, input logic [1:0] m, input logic [3:0] d, output logic [3:0] q); logic [1:0] dv; logic ck; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 1; always_comb case (m) 0: ck = clk; 1: ck = dv[0]; 2: ck = dv[1]; default: ck = 1'b0; endcase always_ff @(posedge ck or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d;
endmodule
