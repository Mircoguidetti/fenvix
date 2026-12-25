//T d_vfunc
module d_vfunc(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] q; function void clr(output logic [7:0] o); o=8'h5; endfunction always_ff @(posedge clk) if (s) clr(q); else q<=q; assign y=q, z=0;
endmodule
