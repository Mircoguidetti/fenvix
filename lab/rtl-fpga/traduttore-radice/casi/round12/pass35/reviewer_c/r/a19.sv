module t(input clk, input [3:0] a, output logic [3:0] y); logic [0:2][3:0] q; always_ff @(posedge clk) begin q[1:2] <= q[0:1]; q[0] <= a; end assign y = q[2]; endmodule
