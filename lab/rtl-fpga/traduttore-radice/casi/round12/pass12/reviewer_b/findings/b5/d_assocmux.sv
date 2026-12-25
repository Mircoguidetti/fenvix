//T d_assocmux
module d_assocmux(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0][7:0] t; always_ff @(posedge clk) begin t<={t[6:0],a}; t[i]<=b; end assign y=t[0]; assign z={t[i],t[7]};
endmodule
