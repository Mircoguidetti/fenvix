module c6(input logic [1:0] cr, input logic [3:0] d, output logic [3:0] q); wire clk = cr[0], rst_n = cr[1]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= d + q; endmodule
