module a2(input clk, input [1:0] i, input [1:0] j, input [7:0] a, input e, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [4][4]; logic [7:0] u [4]; always_comb for (int k=0;k<4;k++) u[k]=w[k*8+:8]; logic [7:0] v [4]; always_ff @(posedge clk) begin t[0] <= u; v <= t[j]; end assign o=v[i], o2=v[0];
endmodule
