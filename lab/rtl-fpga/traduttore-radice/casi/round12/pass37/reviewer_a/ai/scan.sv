module sdff(input logic clk,se,si,d,rn, output logic q); always_ff @(posedge clk or negedge rn) if (!rn) q<=0; else q<= se?si:d; endmodule
module scan(input logic clk, tclk, tm, rn, se, si, input logic [7:0] d, output logic [7:0] q, output logic so); logic c; assign c = tm?tclk:clk; logic [8:0] ch; assign ch[0]=si; assign so=ch[8]; assign q=ch[8:1];
 for (genvar i=0;i<8;i++) sdff f(c,se,ch[i],d[i]^q[(i+3)%8],rn,ch[i+1]); endmodule
