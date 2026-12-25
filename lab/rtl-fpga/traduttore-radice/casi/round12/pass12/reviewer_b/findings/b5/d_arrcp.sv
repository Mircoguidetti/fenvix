//T d_arrcp
module d_arrcp(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] p[4],q[4]; always_ff @(posedge clk) begin if (s) p<=q; else p[i[1:0]]<=a; q<='{p[3],p[0],p[1],b}; end assign y=p[2]; assign z={p[3],q[1]}; 
endmodule
