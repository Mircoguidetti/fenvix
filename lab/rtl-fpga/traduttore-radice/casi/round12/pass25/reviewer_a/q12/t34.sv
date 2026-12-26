
module t34(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic [1:0] st; always @(posedge clk) begin unique case (st) 0: st <= 1; 1: st <= 2; 2: st <= 0; endcase if (rst) st <= 0; end logic [1:0] sx; always @(posedge clk) sx <= rst ? 0 : sx == 2 ? 0 : sx + 1; assign y = st; assign e = sx;
endmodule
