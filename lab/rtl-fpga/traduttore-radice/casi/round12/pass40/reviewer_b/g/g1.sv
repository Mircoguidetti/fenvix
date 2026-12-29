module g1 #(parameter D=256,W=512)(input clk, rst_n, we, input [$clog2(D)-1:0] wa, ra, input [W/8-1:0] be, input [W-1:0] wd, output logic [W-1:0] rd);
 logic [W-1:0] m [D];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<D;i++) m[i]<='0; else if (we) for (int b=0;b<W/8;b++) if (be[b]) m[wa][b*8+:8]<=wd[b*8+:8];
 always_ff @(posedge clk) rd<=m[ra];
endmodule
