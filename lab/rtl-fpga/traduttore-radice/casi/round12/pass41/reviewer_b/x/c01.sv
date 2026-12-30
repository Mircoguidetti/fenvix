module c01(input logic clk, rst_n, input logic [3:0] d, output logic [3:0] q, output logic r1); logic [1:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= '0; else s <= {s[0],1'b1}; wire rn = s[1] | (d == 4'hf); assign r1 = rn; always_ff @(posedge clk or negedge rn) if (!rn) q <= 4'h3; else q <= q + d;
endmodule
