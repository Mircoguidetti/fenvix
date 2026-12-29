// width converter 512->64 with skid, keep, and an lfsr scrambler of 58 bits working on 64 bits a time
module o3(input clk, rst, input v, output r, input [511:0] d, input [63:0] k, input l, output logic ov, input ordy, output logic [63:0] q, output logic [7:0] qk, output logic ql, input byp);
 logic [511:0] h; logic [63:0] hk; logic hl; logic [2:0] ix; logic b; logic [57:0] sc; function automatic logic [121:0] scr(input logic [63:0] x, input logic [57:0] s); logic [57:0] t; logic [63:0] o; t=s; for (int i=0;i<64;i++) begin o[i]=x[i]^t[38]^t[57]; t={t[56:0],o[i]}; end return {t,o}; endfunction
 wire last = ix==7 || (hk >> (8*(ix+4'd1)))==0; wire adv=!ov||ordy; assign r=!b||(last&&adv); wire [121:0] z=scr(h[ix*64+:64],sc);
 always_ff @(posedge clk) if (rst) begin b<=0; ix<=0; ov<=0; sc<='1; end else begin if (adv) begin ov<=b; if (b) begin q<=byp?h[ix*64+:64]:z[63:0]; sc<=z[121:64]; qk<=hk[ix*8+:8]; ql<=hl&last; ix<=last?0:ix+1; if (last) b<=0; end end if (v&r) begin h<=d; hk<=k; hl<=l; b<=1; ix<=0; end end
endmodule
