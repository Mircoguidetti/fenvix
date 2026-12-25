//T d_udp
module d_udp(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire q; mx u(q,s,a[0],b[0]); assign y={8{q}}; assign z=0; endmodule primitive mx(o,s,a,b); output o; input s,a,b; table 1 1 ? : 1; 1 0 ? : 0; 0 ? 1 : 1; 0 ? 0 : 0; ? 1 1 : 1; ? 0 0 : 0; endtable endprimitive module dummy;
endmodule
