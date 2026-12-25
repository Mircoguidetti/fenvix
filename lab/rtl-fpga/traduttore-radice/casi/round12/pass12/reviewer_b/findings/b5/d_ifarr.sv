//T d_ifarr
module d_ifarr(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
bus b_[4](clk); for (genvar g=0;g<4;g++) begin assign b_[g].d = a+g; m1 u(b_[g]); end assign y=b_[0].q^b_[1].q; assign z={b_[2].q,b_[3].q}; endmodule interface bus(input clk); logic [7:0] d,q; modport s(input d,clk,output q); endinterface module m1(bus.s v); always_ff @(posedge v.clk) v.q<=v.d;
endmodule
