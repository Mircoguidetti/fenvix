module sm #(parameter int D = 4, parameter string MODE = "RF", parameter int L = 1) (input logic clk, input logic [7:0] d, output logic [7:0] q); generate if (MODE == "WF") begin always_ff @(posedge clk) q <= d; end else begin always_ff @(posedge clk) q <= d + D; end endgenerate endmodule
module n6 (input logic clk, input logic [7:0] d, output logic [7:0] q); sm #(.MODE("RF")) u (.*); endmodule
module sn #(parameter MODE = "RF") (input logic clk, input logic [7:0] d, output logic [7:0] q); generate if (MODE == "WF") begin always_ff @(posedge clk) q <= d; end else begin always_ff @(posedge clk) q <= d + 1; end endgenerate endmodule
module n6b (input logic clk, input logic [7:0] d, output logic [7:0] q); sn #(.MODE("RF")) u (.*); endmodule
module n6c (input logic clk, input logic [7:0] d, output logic [7:0] q); sm #(.MODE("GENERIC")) u (.*); endmodule
