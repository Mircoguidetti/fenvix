package p3; parameter int NM=3; typedef enum int unsigned {A,B,C} e_t; parameter int MAP [NM][2] = '{'{0,4},'{4,3},'{7,9}}; function automatic int unsigned total(int n); total=0; for (int i=0;i<n;i++) total+=MAP[i][1]; endfunction endpackage
module g3 import p3::*; #(localparam int T=total(NM))(input logic clk, input logic [T-1:0] f, input e_t s, output logic [15:0] o, output logic [NM-1:0] p);
 for (genvar i=0;i<NM;i++) begin : gg localparam LO=MAP[i][0], W=MAP[i][1]; wire [W-1:0] x=f[LO+:W]; if (W>8) begin : big assign p[i]=^x[7:0]; end else if (W>3) begin : mid assign p[i]=&x; end else assign p[i]=|x; end
 always_ff @(posedge clk) case (s) A: o<=16'(gg[0].x); B: o<=16'(gg[1].x); C: o<=16'(gg[2].x); default: o<='1; endcase
endmodule
