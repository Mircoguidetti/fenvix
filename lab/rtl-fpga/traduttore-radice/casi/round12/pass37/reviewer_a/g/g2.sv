module g2(input logic clk,rst, input logic [3:0] op, input logic [63:0] a,b, output logic [63:0] y, output logic z);
 logic [63:0] r; logic [127:0] mu; logic signed [63:0] sa,sb; assign sa=a; assign sb=b; assign mu=$signed({a[63]&op[0],a})*$signed({b[63]&op[1],b});
 always_comb begin priority case (1'b1) op==0: r=a+b; op==1: r=a-b; op==2: r=64'(sa<sb); op==3: r=64'(a<b); op==4: r=mu[63:0]; op==5: r=mu[127:64]; op==6: r=sa>>>b[5:0]; op==7: r=a<<b[5:0]; op==8: r={32'(sa[31:0]*sb[31:0]),32'(a[31:0]+b[31:0])}; op==9: r=(b==0)?'1:a/b; op==10: r=(b==0)?a:sa%sb; op==11: r={<<8{a}}; op==12: r=64'($signed(a[15:0]))+64'($signed(b[7:0])); default: r=a^b; endcase z=~|r; end
 always_ff @(posedge clk) if (rst) y<='0; else y<=r;
endmodule
