module dbuf #(parameter D=32, W=64)(input logic clk, rst_n, swap, we, input logic [4:0] wa, input logic [W/8-1:0] be, input logic [W-1:0] wd, input logic re, input logic [4:0] ra, output logic [W-1:0] rd, output logic rv);
  logic bank; logic [W-1:0] m [2][D]; 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) bank <= 0; else if (swap) bank <= ~bank;
  always_ff @(posedge clk) begin if (we) for (int i=0;i<W/8;i++) if (be[i]) m[bank][wa][i*8 +: 8] <= wd[i*8 +: 8]; if (re) rd <= m[~bank][ra]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rv <= 0; else rv <= re;
endmodule
