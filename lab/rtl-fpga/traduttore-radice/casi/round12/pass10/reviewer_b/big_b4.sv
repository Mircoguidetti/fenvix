module b4 #(parameter E=128, W=48)(input clk, we, input [6:0] wa, input [W-1:0] wd, wm, input wv, input [W-1:0] key, output logic hit, output logic [6:0] idx, output logic multi, input inv, input [W-1:0] ik);
 logic [W-1:0] t [E], m [E]; logic [E-1:0] v, h, ih;
 always_ff @(posedge clk) begin if (we) begin t[wa]<=wd; m[wa]<=wm; end for (int i=0;i<E;i++) if (inv && ih[i]) v[i]<=0; if (we) v[wa]<=wv; end
 always_comb for (int i=0;i<E;i++) begin h[i] = v[i] && ((t[i]^key)&m[i])=='0; ih[i] = t[i]==ik; end
 logic [6:0] ix; logic any, mu; always_comb begin ix='0; any=0; mu=0; for (int i=0;i<E;i++) if (h[i]) begin if (any) mu=1; else ix=7'(i); any=1; end end
 always_ff @(posedge clk) begin hit<=any; idx<=ix; multi<=mu; end
endmodule
