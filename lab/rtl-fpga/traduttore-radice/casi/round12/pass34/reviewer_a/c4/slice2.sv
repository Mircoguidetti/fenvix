module t(input clk, input [7:0] d, input [1:0] s, output logic [7:0] y [3:0]); logic [7:0] a [0:3]; always_ff @(posedge clk) begin a <= '{d, a[0], a[1], a[2]}; end assign y = a; endmodule
