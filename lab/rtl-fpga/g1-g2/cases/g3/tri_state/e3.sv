module a(input clk,input oe,input sel,input d,output reg y); reg q; always @(posedge clk) begin q<=d; if (sel) y<=1'b0; else if (oe) y<=q; else y<=1'bz; end endmodule
