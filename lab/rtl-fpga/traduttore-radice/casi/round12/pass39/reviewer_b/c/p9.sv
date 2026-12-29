module t(input logic clk, input logic [7:0] x, input logic [1:0] sel, output logic [7:0] y);
 logic [7:0] w [0:4]; assign w[4]=x;
 always_ff @(posedge clk) w[sel] <= w[sel+1] + 1;
 assign y=w[sel]; endmodule