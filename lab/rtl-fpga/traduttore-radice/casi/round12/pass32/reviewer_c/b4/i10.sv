module m(input clk, input we, input [1:0] a, input [3:0] d, output reg [3:0] q); reg [3:0] mem [0:3]; always @(posedge clk) begin if (we) mem[a] <= d; q <= mem[a]; end endmodule
module t(input clk, input we, input [1:0] a, input [3:0] d, output [3:0] o); logic [3:0] q; initial q = 4'hf; m u(.clk, .we, .a, .d, .q); assign o = q; endmodule
