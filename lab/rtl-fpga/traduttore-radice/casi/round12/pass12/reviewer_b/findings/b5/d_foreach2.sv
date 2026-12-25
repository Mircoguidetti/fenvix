//T d_foreach2
module d_foreach2(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [1:0][3:0][1:0] t; always_ff @(posedge clk) foreach (t[p,q]) t[p][q]<= {a[p*4+q],b[q]}; assign z=t; always_comb begin y=0; foreach (t[p]) y^=t[p]; end
endmodule
