//C clk=2
module b_u #(parameter MODE = "SLOW", parameter real F = 50.0e6, parameter integer B = 115200)(input clk, input rst, output reg tick); localparam integer D = $rtoi(F / B / 40.0); reg [15:0] c; generate if (MODE == "FAST") begin always @(posedge clk) if (rst) begin c <= 0; tick <= 0; end else if (c == D - 1) begin c <= 0; tick <= 1; end else begin c <= c + 1; tick <= 0; end end else always @(posedge clk) tick <= ~rst; endgenerate endmodule
module b_strparam(input clk, input rst, output a, output b); b_u #(.MODE("FAST")) u(clk, rst, a); b_u v(clk, rst, b); endmodule
