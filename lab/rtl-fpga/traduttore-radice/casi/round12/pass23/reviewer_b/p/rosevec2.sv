module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_ff @(posedge clk) y<={$rose(a>b),$rose(a+b),$past(a[3:0]+b),$fell(|a)}; logic [7:0] p,o; logic [7:0] sm; assign sm=a+b; logic [7:0] ps; always_ff @(posedge clk) begin p<=a;o<=b; ps<=sm; r<={(a>b)&!(p>o),sm[0]&!ps[0],8'(p[3:0]+o),!(|a)&(|p)}; end

endmodule
