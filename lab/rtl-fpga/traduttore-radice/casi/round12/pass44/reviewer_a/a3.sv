// wide shift buffer 1024 bit with read-modify at moving places + partial selects + unaligned position
module a3(input clk, input [3:0] p, input [1:0] md, input [63:0] d, input we, output logic [1023:0] b, output logic [63:0] o, output logic [127:0] u);
 logic [1023:0] n;
 always_comb begin n=b; if (we) begin n[p*64 +: 64] = d; if (md[0]) n[(p^4'd1)*64+32 +: 32] = n[p*64 +: 32]; if (md[1]) n[{p,6'd0} +: 8] = 8'(n[p*64+8 +: 8] + 1); end o = n[(4'(p+1))*64 +: 64]; u = {n[p*64+:64], n[4'(15-p)*64+:64]}; end
 always_ff @(posedge clk) b<=n;
endmodule
