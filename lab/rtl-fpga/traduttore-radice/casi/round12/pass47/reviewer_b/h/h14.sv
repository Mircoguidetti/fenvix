module h14(input logic clk, rst, input logic [7:0] a, output logic [7:0] y); always_ff @(posedge clk, posedge rst) if (rst) y <= '0; else begin y[3:0] <= a[3:0]; y[7:4] <= y[3:0]; end endmodule
