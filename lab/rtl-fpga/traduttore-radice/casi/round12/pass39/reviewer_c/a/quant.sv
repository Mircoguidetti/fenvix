// requantisation: 32b acc * 16b mult >> shift with rounding, zero point, saturation; 8 lanes
module quant #(parameter L=8)(input clk, input rst_n, input logic iv, input logic signed [31:0] acc [L], input logic [15:0] mul, input logic [5:0] sh, input logic signed [8:0] zp, input logic [1:0] mode, output logic signed [L-1:0][7:0] q, output logic ov);
  logic signed [48:0] p [L]; logic signed [48:0] rnd [L]; logic signed [48:0] sft [L]; logic [1:0] v; logic [5:0] sh1; logic signed [8:0] zp1; logic [1:0] m1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= 0; else v <= {v[0],iv};
  assign ov=v[1];
  always_ff @(posedge clk) begin sh1<=sh; zp1<=zp; m1<=mode; end
  for (genvar i=0;i<L;i++) begin
    always_ff @(posedge clk) if (iv) p[i] <= acc[i]*$signed({1'b0,mul});
    always_comb begin
      rnd[i] = (sh1==0) ? 49'sd0 : (49'sd1 <<< (sh1-1));
      unique case (m1) 2'd0: sft[i]=(p[i]+rnd[i])>>>sh1; 2'd1: sft[i]=p[i]>>>sh1; 2'd2: sft[i]=(p[i] + (p[i]<0 ? rnd[i]-1 : rnd[i]))>>>sh1; default: sft[i]=p[i]/$signed(49'(16)); endcase
      sft[i]=sft[i]+zp1;
    end
    always_ff @(posedge clk) if (v[0]) q[i] <= sft[i]>127 ? 8'sd127 : sft[i]<-128 ? -8'sd128 : sft[i][7:0];
  end
endmodule
