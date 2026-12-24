//C clk=2
module f_pubrw(input clk, input [3:0] d, output [3:0] y); reg [3:0] q /*verilator public_flat_rw @(posedge clk)*/; reg [3:0] p /*verilator public_flat_rd*/; always @(posedge clk) begin q <= d; p <= q; end assign y = p + 1; endmodule
