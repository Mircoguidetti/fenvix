module t_wb(input clk, input [7:0] a, output [7:0] y); logic [47:0] v; wire [5:0] n = 60; always_ff @(posedge clk) begin v[n +: 8] <= a; v[7:0] <= a; end assign y = v[7:0] ^ v[47:40]; endmodule
