module t21(input clk, rst, input [7:0] d, output logic [7:0] q, input ld); // async load (set and reset both data)
 always_ff @(posedge clk or posedge rst or posedge ld) if (rst) q <= 0; else if (ld) q <= d; else q <= q + 1; endmodule
