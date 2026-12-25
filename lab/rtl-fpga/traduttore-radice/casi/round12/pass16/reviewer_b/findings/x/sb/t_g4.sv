virtual class C#(parameter int W=8); static function logic [W-1:0] rev(input logic [W-1:0] x); for (int i=0;i<W;i++) rev[i]=x[W-1-i]; endfunction endclass
module gp #(parameter type T = logic [7:0], parameter string M = "FAST", parameter int V[3] = '{1,2,3}) (input clk, input T a [2], output T y [2]); always_ff @(posedge clk) if (M == "FAST") begin y[0] <= a[1] + V[2]; y[1] <= a[0]; end else y <= a; endmodule
module iop(inout [3:0] p, input oe, input [3:0] d, output [3:0] q); assign p = oe ? d : 4'bz; assign q = p; endmodule
module t_g4(input clk, input [7:0] a, output logic [7:0] y); let mx(p, q) = p > q ? p : q; always_ff @(posedge clk) begin y <= mx(a, y); if (y > 200) $display("%d", y); end initial begin if ($bits(a) != 8) $fatal(1, "x"); end final $display("end"); endmodule
