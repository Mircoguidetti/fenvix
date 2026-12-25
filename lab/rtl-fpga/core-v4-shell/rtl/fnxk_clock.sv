// The clock of the cores, from the 100 MHz clock that the shell gives for the HBM (clk_hbm_ref: the one the generators of AWS use too).
// Frequency = 100 * MULT / DIV; make_clock.py finds the two numbers and writes them in fnxk_clock_cfg.vh together with the constraints.
// Its own feedback path: no phase relation with any other clock is wanted, everything crosses in fnxk_crossing.
module fnxk_clock #(
  parameter int  CROSSING = 1,                 // 0: no generator, the clock is clk_main_a0
  parameter real MULT = 10.0,
  parameter real DIV = 5.0
) (
  input  logic clk_main_a0, clk_hbm_ref, mmcm_rst,
  output logic clk_core, locked
);
  if (CROSSING == 0) begin : g_same
    assign clk_core = clk_main_a0;
    assign locked = 1'b1;
    /* verilator lint_off UNUSEDSIGNAL */
    wire unused = &{1'b0, clk_hbm_ref, mmcm_rst};
    /* verilator lint_on UNUSEDSIGNAL */
  end else begin : g_mmcm
    logic feedback, clk_out;
    /* verilator lint_off PINCONNECTEMPTY */
    MMCME4_ADV #(.BANDWIDTH("OPTIMIZED"), .COMPENSATION("INTERNAL"), .CLKIN1_PERIOD(10.0), .DIVCLK_DIVIDE(1),
                 .CLKFBOUT_MULT_F(MULT), .CLKOUT0_DIVIDE_F(DIV)) u_mmcm (
      .CLKIN1(clk_hbm_ref), .CLKIN2(1'b0), .CLKINSEL(1'b1), .CLKFBIN(feedback), .CLKFBOUT(feedback), .CLKOUT0(clk_out),
      .LOCKED(locked), .RST(mmcm_rst), .PWRDWN(1'b0),
      .DADDR(7'b0), .DCLK(1'b0), .DEN(1'b0), .DI(16'b0), .DWE(1'b0), .PSCLK(1'b0), .PSEN(1'b0), .PSINCDEC(1'b0), .CDDCREQ(1'b0),
      .CLKFBOUTB(), .CLKFBSTOPPED(), .CLKINSTOPPED(), .CLKOUT0B(), .CLKOUT1(), .CLKOUT1B(), .CLKOUT2(), .CLKOUT2B(), .CLKOUT3(), .CLKOUT3B(),
      .CLKOUT4(), .CLKOUT5(), .CLKOUT6(), .DO(), .DRDY(), .PSDONE(), .CDDCDONE());
    /* verilator lint_on PINCONNECTEMPTY */
    BUFG u_bufg (.I(clk_out), .O(clk_core));
  end
endmodule
