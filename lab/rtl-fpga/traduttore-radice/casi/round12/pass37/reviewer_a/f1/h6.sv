module h6(input logic clk, input logic [4095:0] d, input logic [6:0] rot, input logic [127:0] m, output logic [4095:0] q, output logic [11:0] pc, output logic par);
 logic [127:0][31:0] x,y; assign x=d; always_comb begin y=x; for (int s=0;s<7;s++) if (rot[s]) begin logic [127:0][31:0] t; for (int i=0;i<128;i++) t[i]=y[(i+(1<<s))%128]; y=t; end for (int i=0;i<128;i++) if (!m[i]) y[i]='0; end
 always_ff @(posedge clk) begin q<=y; pc<=12'($countones(m)); par<=^d; end
endmodule
