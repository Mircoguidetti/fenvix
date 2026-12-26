module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q,p;
always_ff @(posedge clk) begin for (int k=0;k<8;k++) begin if (a[k]) begin q<=k; break; end q<=8; end end
always_ff @(posedge clk) begin casez(a) 8'b???????1:p<=0;8'b??????10:p<=1;8'b?????100:p<=2;8'b????1000:p<=3;8'b???10000:p<=4;8'b??100000:p<=5;8'b?1000000:p<=6;8'b10000000:p<=7;default:p<=8; endcase end
assign y=q; assign r=p;

endmodule
