module n #(parameter logic [3:0] A = 7)(input [3:0] a = A, input clk, output logic [3:0] y); logic [3:0] s = a ^ 4'd2; logic f = (a == A);
  always_ff @(posedge clk) begin s <= s + 1; if (!f) s <= 0; end assign y = s; endmodule
module t(input clk, output [3:0] y, z);
  n #(5) v(.a(4'd1), .clk(clk), .y(y)); n w(.clk(clk), .y(z));
endmodule
