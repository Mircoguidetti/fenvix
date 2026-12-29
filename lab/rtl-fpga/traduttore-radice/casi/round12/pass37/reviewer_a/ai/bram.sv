module bram #(parameter D=64,W=32)(input logic clk, input logic ena,enb, input logic [W/8-1:0] wea, input logic [$clog2(D)-1:0] aa,ab, input logic [W-1:0] da, output logic [W-1:0] qa,qb, output logic [W-1:0] qb2);
 (* ram_style="block" *) logic [W-1:0] m [D];
 always_ff @(posedge clk) if (ena) begin for (int i=0;i<W/8;i++) if (wea[i]) m[aa][i*8+:8] <= da[i*8+:8]; qa <= m[aa]; end
 always_ff @(posedge clk) begin if (enb) qb <= m[ab]; qb2 <= qb; end
endmodule
