module lt2048(input en, input [2047:0] a,b, output logic f, output logic g); always_latch if(en) begin f=1'b0; for(int i=0;i<2048;i++) if(a[i]) f = f & b[i] | ~b[2047-i]; g=f; end endmodule
