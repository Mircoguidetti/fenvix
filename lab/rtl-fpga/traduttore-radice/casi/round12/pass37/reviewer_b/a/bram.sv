module bram #(parameter D=32,W=32)(input clk, input ena, enb, input [W/8-1:0] we, input [$clog2(D)-1:0] aa, ab, input [W-1:0] di, output reg [W-1:0] qa, qb, output reg [W-1:0] qb2);
  reg [W-1:0] m[D];
  always @(posedge clk) if (ena) begin for(int i=0;i<W/8;i++) if(we[i]) m[aa][i*8+:8] <= di[i*8+:8]; qa <= m[aa]; end
  always @(posedge clk) if (enb) begin qb <= m[ab]; end
  always @(posedge clk) qb2<=qb;
endmodule
