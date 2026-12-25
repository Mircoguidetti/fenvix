// top=t
module t(input clk, rst_n, input [3:0] a, input [31:0] wd, input we, output logic [31:0] rd, output logic irq, input [7:0] hw); // CSR block w/ unpacked struct
 typedef struct {logic en; logic [7:0] thr; logic [15:0] cnt; logic st;} regs_t; regs_t r;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r.en<=0; r.thr<=8'hff; r.cnt<=0; r.st<=0; end else begin if (r.en) r.cnt<=r.cnt+hw; if (r.cnt[7:0]>r.thr) r.st<=1; if (we) case (a) 0: r.en<=wd[0]; 1: r.thr<=wd[7:0]; 2: r.st<=r.st&~wd[0]; default:; endcase end
 always_comb case (a) 0: rd={31'b0,r.en}; 1: rd={24'b0,r.thr}; 2: rd={31'b0,r.st}; 3: rd={16'b0,r.cnt}; default: rd='0; endcase assign irq=r.st; endmodule
