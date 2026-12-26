module spi(input sck, input cs_n, input mosi, output logic miso, input clk, input rst_n, output logic [7:0] rb, output logic rbv, input [7:0] tb);
 logic [2:0] n; logic [7:0] sr, hold; logic tog, load; logic [2:0] t; logic so;
 always_ff @(posedge sck or posedge cs_n) if(cs_n) begin n<=0; sr<=0; end else begin n<=n+1; sr<={sr[6:0],mosi}; if(n==7) begin hold<={sr[6:0],mosi}; end end
 always_ff @(posedge sck or negedge rst_n) if(!rst_n) tog<=0; else if(!cs_n && n==7) tog<=~tog;
 always_ff @(negedge sck or posedge cs_n) if(cs_n) so<=tb[7]; else so<=tb[7-n];
 assign miso = cs_n ? 1'b0 : so;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin t<=0; rb<=0; rbv<=0; end else begin t<={t[1:0],tog}; rbv<=t[2]^t[1]; if(t[2]^t[1]) rb<=hold; end
endmodule
