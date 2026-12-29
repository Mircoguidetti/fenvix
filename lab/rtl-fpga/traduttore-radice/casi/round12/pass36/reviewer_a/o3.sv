module o3(input logic clk, rst_n, input logic [7:0] d, input logic sel, output logic [7:0] q, p);
 logic a1,a2,b1,b2,dv; always_ff @(posedge clk or negedge rst_n) if(!rst_n) dv<=0; else dv<=!dv;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) a1<=0; else a1<=!sel&!b2; always_ff @(negedge clk or negedge rst_n) if(!rst_n) a2<=0; else a2<=a1;
 always_ff @(posedge dv or negedge rst_n) if(!rst_n) b1<=0; else b1<=sel&!a2; always_ff @(negedge dv or negedge rst_n) if(!rst_n) b2<=0; else b2<=b1;
 wire ck=(clk&a2)|(dv&b2); always_ff @(posedge ck or negedge rst_n) if(!rst_n) q<=0; else q<=q+d; always_ff @(posedge ck) p<=q; endmodule
