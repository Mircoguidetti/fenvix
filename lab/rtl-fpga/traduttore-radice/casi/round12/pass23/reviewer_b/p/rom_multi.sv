module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] p; logic [12:0] q; always_comb begin p=0; q='1; case(a[4:0]) 1:begin p=3; q=9; end 2: p=4; 7: q=13'h1abc; 9,10,11: begin p=a[1:0]; q=77; end 31: {p,q}=17'h1ffff; default:; endcase end assign y={p,q}; assign r=a[4:0]==1?{4'd3,13'd9}:a[4:0]==2?{4'd4,13'h1fff}:a[4:0]==7?{4'd0,13'h1abc}:(a[4:0]>8&&a[4:0]<12)?{2'd0,a[1:0],13'd77}:a[4:0]==31?17'h1ffff:17'h1fff;

endmodule
