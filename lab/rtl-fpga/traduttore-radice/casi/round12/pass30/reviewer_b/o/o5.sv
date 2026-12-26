// t - clk=2
module t(input clk, input [3:0] a, input [31:0] ad, input [7:0] d, input w, output logic [7:0] q, output logic [7:0] p[2]); logic [7:0] m [16]; always_ff @(posedge clk) begin if(w && ad[31:6]==0) m[ad[5:2]]<=d; if(ad<32'd12) m[ad[4:2]+8]<=d+1; end assign q=m[a]; assign p='{m[a], m[ad[3:0]]}; endmodule
