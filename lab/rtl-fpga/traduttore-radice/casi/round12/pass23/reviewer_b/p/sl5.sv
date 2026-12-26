module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] m[2][4]; logic [3:0] n[4]; always_comb begin foreach(m[p,q]) m[p][q]=w[(p*4+q)*4+:4]; n=m[i[0]]; y={n[0],n[3]}; end assign r=i[0]?{w[19:16],w[31:28]}:{w[3:0],w[15:12]};

endmodule
