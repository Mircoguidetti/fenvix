module q24(input logic clk, input logic [3:0][7:0] a, output logic [3:0][7:0] y); always_ff @(posedge clk) begin y[3:2] <= a[1:0]; {y[1], y[0]} <= {a[2][7:0], a[3]}; end endmodule
