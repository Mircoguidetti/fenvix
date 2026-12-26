module a3(input clk, input [1:0] i, input [1:0] j, input [7:0] a, input e, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [4][4]; logic [7:0] u [4]; always_comb for (int k=0;k<4;k++) u[k]=w[k*8+:8]; logic [7:0] v [4]; assign v = t[1]; always_ff @(posedge clk) t[1] <= u; assign o=v[i], o2=v[0];
endmodule
