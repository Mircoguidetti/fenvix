
module tr11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] r=0; always_ff @(posedge clk) r<=8'({<<{a[7:0]}}); assign y=r; logic [15:0] s=0; always_ff @(posedge clk) s<={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; assign e=s; endmodule 
