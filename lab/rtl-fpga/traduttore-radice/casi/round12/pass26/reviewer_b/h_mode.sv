//C clk=2
module baud #(parameter MODE = "FAST", parameter real F = 50.0, parameter integer B = 9600)(input clk, input r, output reg t, output [15:0] v);
  localparam integer D = $rtoi(F * 1000.0 / B + 0.5); localparam W = $clog2(D + 1); assign v = D;
  reg [W-1:0] c; generate if (MODE == "FAST") begin always @(posedge clk) begin t <= 0; if (r) c <= 0; else if (c == D - 1) begin c <= 0; t <= 1; end else c <= c + 1; end end
  else case (MODE) "SLOW", "MID": always @(posedge clk) begin c <= c + 1; t <= &c; end default: always @(posedge clk) t <= ~t; endcase endgenerate
endmodule
module mode(input clk, input r, output [3:0] t, output [15:0] v, w);
  baud #("FAST", 50.0, 9600) a(clk, r, t[0], v); baud #(.MODE("MID"), .B(4800)) b(clk, r, t[1], w); baud #(.MODE("X")) c(clk, r, t[2], ); baud #(.B(12500)) d(.clk(clk), .r(r), .t(t[3]), .v());
endmodule
