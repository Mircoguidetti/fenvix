module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; always_ff @(posedge clk) begin for(int z=0;z<3;z++) q<=q+a; end logic [7:0] p; always_ff @(posedge clk) p<=p+a; assign y=q; assign r=p;

endmodule
