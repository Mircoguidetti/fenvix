module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; int n; initial begin n=0; q=1; while(q<100) begin q=q*3; n++; end end always_ff @(posedge clk) q<=q+n; assign y={q,n[7:0]}; logic [7:0] u=243; always_ff @(posedge clk) u<=u+5; assign r={u,8'd5};

endmodule
