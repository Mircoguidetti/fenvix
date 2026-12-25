module t_g3(input clk, input [7:0] a, output reg [7:0] o); localparam K = 3; reg [7:0] w; initial w = 5; always @* begin w = K; if (K > 2) w = K + 1; end always @(posedge clk) o <= w + a; endmodule
