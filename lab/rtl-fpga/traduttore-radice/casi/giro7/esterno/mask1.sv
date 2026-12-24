module mask1(input clk, input [3:0] b, input [3:0] c, output reg [15:0] u, output reg [3:0] r);
// u: x / x allungato, Verilator da' 1 o 0 secondo -fno-expand (instabile). r: x / x a 4 bit, stabile in Verilator e diverso dal traduttore
always @(posedge clk) begin u <= (b | 4'h0) / b; r <= (c | 4'h0) / c; end
endmodule
