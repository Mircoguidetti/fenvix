// AXI-lite register bank with byte strobes, write-1-to-clear, shadowed 64 bit counter
module v01 #(parameter int N=6)(input logic clk, rst_n, input logic awvalid, wvalid, bready, arvalid, rready, input logic [7:0] awaddr, araddr, input logic [31:0] wdata, input logic [3:0] wstrb, input logic [N-1:0] irq_i,
 output logic awready, wready, bvalid, arready, rvalid, irq_o, output logic [1:0] bresp, rresp, output logic [31:0] rdata);
  typedef struct packed { logic [15:0] hi; logic signed [7:0] mid; logic en; logic [6:0] lo; } ctl_t;
  ctl_t ctl; logic [N-1:0] sta, ena; logic [63:0] cnt; logic [31:0] shadow; logic [31:0] scratch [0:3];
  logic aw_q, w_q; logic [7:0] aw_a; logic [31:0] w_d; logic [3:0] w_s;
  function automatic logic [31:0] merge(input logic [31:0] o, n, input logic [3:0] s);
    foreach (s[i]) merge[i*8 +: 8] = s[i] ? n[i*8 +: 8] : o[i*8 +: 8];
  endfunction
  assign awready = !aw_q, wready = !w_q; wire go = aw_q && w_q && (!bvalid || bready);
  assign arready = !rvalid || rready; assign irq_o = |(sta & ena);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin
    aw_q <= 0; w_q <= 0; aw_a <= '0; w_d <= '0; w_s <= '0; bvalid <= 0; bresp <= 0; ctl <= '{hi:16'hBEEF, mid:-8'sd3, default:'0}; sta <= '0; ena <= '0; scratch <= '{default:32'hA5}; cnt <= '1 - 64'd5;
  end else begin
    if (awvalid && awready) begin aw_q <= 1; aw_a <= awaddr; end
    if (wvalid && wready) begin w_q <= 1; {w_s, w_d} <= {wstrb, wdata}; end
    if (bready) bvalid <= 0;
    cnt <= cnt + 64'(ctl.en) + 64'($signed(ctl.mid));
    sta <= sta | irq_i;
    if (go) begin
      aw_q <= 0; w_q <= 0; bvalid <= 1; bresp <= 2'b00;
      unique case (aw_a[7:2]) inside
        6'd0: ctl <= merge(ctl, w_d, w_s);
        6'd1: sta <= (sta & ~N'(merge(0, w_d, w_s))) | irq_i;
        6'd2: ena <= N'(merge(32'(ena), w_d, w_s));
        [6'd8:6'd11]: scratch[aw_a[3:2]] <= merge(scratch[aw_a[3:2]], w_d, w_s);
        default: bresp <= 2'b10;
      endcase
    end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rvalid <= 0; rdata <= '0; rresp <= '0; shadow <= '0; end
    else if (arready) begin rvalid <= arvalid; rresp <= '0;
      if (arvalid) case (araddr[7:2]) inside
        0: rdata <= ctl; 1: rdata <= 32'(sta); 2: rdata <= 32'(ena); 4: begin rdata <= cnt[31:0]; shadow <= cnt[63:32]; end 5: rdata <= shadow;
        [8:11]: rdata <= scratch[araddr[3:2]]; default: begin rdata <= 32'hDEAD_BEEF; rresp <= 2'b10; end endcase end
endmodule
