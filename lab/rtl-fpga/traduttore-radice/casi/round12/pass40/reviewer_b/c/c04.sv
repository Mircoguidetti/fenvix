// glitch-free clock mux, divider by 3 and by 2, reset sync
module c04(input clk_a, clk_b, rst_n, sel, input [7:0] d, output logic [7:0] qa, qm, q3, output logic clk3o);
 logic ea1,ea2,eb1,eb2; logic [1:0] rs; wire rn = rs[1];
 always_ff @(posedge clk_a or negedge rst_n) if(!rst_n) rs<=0; else rs<={rs[0],1'b1};
 always_ff @(posedge clk_a or negedge rst_n) if(!rst_n) ea1<=0; else ea1<=~sel & ~eb2; always_ff @(negedge clk_a or negedge rst_n) if(!rst_n) ea2<=0; else ea2<=ea1;
 always_ff @(posedge clk_b or negedge rst_n) if(!rst_n) eb1<=0; else eb1<=sel & ~ea2; always_ff @(negedge clk_b or negedge rst_n) if(!rst_n) eb2<=0; else eb2<=eb1;
 wire cm = (clk_a & ea2) | (clk_b & eb2);
 logic [1:0] c3; logic d3; always_ff @(posedge clk_a or negedge rn) if(!rn) begin c3<=0; d3<=0; end else begin c3 <= c3==2 ? 0 : c3+1; d3 <= c3==0; end assign clk3o=d3;
 always_ff @(posedge clk_a or negedge rn) if(!rn) qa<=0; else qa<=d;
 always_ff @(posedge cm or negedge rst_n) if(!rst_n) qm<=0; else qm<=qm+d;
 always_ff @(posedge d3) q3<=q3^qa;
endmodule
