module t(input clk, input signed [31:0] d32, input signed [62:0] d63, input [7:0] n, output logic [7:0] a,b, output logic [39:0] c,d, output logic [7:0] e);
 wire [63:0] s64=64'(n); wire [95:0] s96=96'(n);
 always_comb begin a=8'(d32>>>s64); b=8'(d32>>>s96); c=40'(d63>>>s64); d=40'(d63>>>s96); e=8'(d32>>>n[5:0]); end
endmodule
