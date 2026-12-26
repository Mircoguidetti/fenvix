module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0][7:0] T='{8'h12,8'h34,8'h56,8'h78}; logic [7:0] q=T[1], z; logic [1:0] n=2; initial z=T[n]+T[0]; always_ff @(posedge clk) begin q<=T[i[1:0]]; z<=q; end assign y={q,z}; logic [7:0] u=8'h56,v=8'(8'h34+8'h78); always_ff @(posedge clk) begin u<=8'(32'h12345678>>(8*i[1:0])); v<=u; end assign r={u,v};

endmodule
