// One access that must stop with a message for each +CASE (prova_errors.py has the message of each one). Period 10, rising edges
// at 5, 15, ... The register r counts, so the lines after the access show whether something was written anyway.
`timescale 1ns/1ns
module tb;
  import uvm_pkg::*;
  bit clk = 0; reg rst = 1; reg [31:0] key = 0; reg [7:0] d = 3;
  wire [7:0] q, y, z; wire par;
  wire [7:0] early_q; early two(.clk(clk), .key(key), .d(d), .q(early_q));
  wire [7:0] wide_q; wide three(.clk(clk), .rst(rst), .key(key), .d(d), .ra(2'd0), .q(wide_q), .r());
  vector four(.clk(clk), .rst(rst), .key(key), .d(d), .b(), .q());
  import "DPI-C" context function int deposit_xz(string path, int a, int b);     // xz.cpp
  errs dut(.clk(clk), .rst(rst), .key(key), .d(d), .q(q), .y(y), .z(z), .par(par));
  string what; uvm_hdl_data_t v = 40; int got; bit at_edge = 0;
  always #5 begin       // the write comes first, then the clock rises: the bench cannot know it
    if (what == "edge_same_instant" && $time == 105) got = uvm_hdl_deposit("tb.dut.r", v);
    clk = !clk;
  end
  // the block that Verilator runs after the wrapper's one is not known: `#0` after the edge is after both
  task done(); $display("%0t %s returns %0d", $time, what, got); endtask
  initial begin
    void'($value$plusargs("CASE=%s", what));
    #42 rst = 0; #60;                           // 102: between two edges, clock low
    if (what == "index_note") got = uvm_hdl_deposit("tb.three.wp", v);
    else if (what == "index_note_once") begin void'(uvm_hdl_deposit("tb.three.wp", v)); got = uvm_hdl_deposit("tb.three.wp", v); end
    else if (what == "index_note_other") begin void'(uvm_hdl_deposit("tb.three.wp", v)); got = uvm_hdl_deposit("tb.three.np", v); end
    else if (what == "index_note_many") got = uvm_hdl_deposit("tb.three.ap", v);
    else if (what == "vector_note") begin v = 9; got = uvm_hdl_deposit("tb.four.idx", v); end
    else if (what == "none") got = uvm_hdl_deposit("tb.dut.r", v);
    else if (what == "unknown") got = uvm_hdl_deposit("tb.dut.nothing", v);
    else if (what == "unknown_read") got = uvm_hdl_read("tb.dut.nothing", v);
    else if (what == "unknown_check") got = uvm_hdl_check_path("tb.dut.nothing");
    else if (what == "wire") got = uvm_hdl_read("tb.dut.next", v);
    else if (what == "port") got = uvm_hdl_deposit("tb.dut.d", v);
    else if (what == "removed") got = uvm_hdl_deposit("tb.dut.never", v);
    else if (what == "removed_read") got = uvm_hdl_read("tb.dut.never", v);
    else if (what == "empty") got = uvm_hdl_read("", v);
    else if (what == "outside") got = uvm_hdl_read("tb.other.r", v);
    else if (what == "chip_only") got = uvm_hdl_read("tb.dut", v);
    else if (what == "memory_write") got = uvm_hdl_deposit("tb.dut.m[3]", v);
    else if (what == "memory_whole") got = uvm_hdl_read("tb.dut.m", v);
    else if (what == "memory_index") got = uvm_hdl_read("tb.dut.m[16]", v);
    else if (what == "memory_negative") got = uvm_hdl_read("tb.dut.m[-1]", v);
    else if (what == "memory_name") got = uvm_hdl_read("tb.dut.m[ptr]", v);
    else if (what == "bit_outside") got = uvm_hdl_deposit("tb.dut.r[8]", v);
    else if (what == "slice_outside") got = uvm_hdl_read("tb.dut.r[8:1]", v);
    else if (what == "slice_reversed") got = uvm_hdl_read("tb.dut.r[1:4]", v);
    else if (what == "two_slices") got = uvm_hdl_read("tb.dut.r[7:0][3:0]", v);
    else if (what == "bit_empty") got = uvm_hdl_read("tb.dut.r[]", v);
    else if (what == "bracket") got = uvm_hdl_read("tb.dut.r]", v);
    else if (what == "value_x") got = deposit_xz("tb.dut.r", 40, 40);
    else if (what == "value_z") got = deposit_xz("tb.dut.r", 0, 255);
    else if (what == "x_above") got = deposit_xz("tb.dut.r", 40, 256);            // above the register: not used
    else if (what == "value_one_x") got = deposit_xz("tb.dut.r", 0, 8);
    else if (what == "wide_1024") begin v = 0; got = uvm_hdl_read("tb.dut.w1024", v); $display("%h", v); end
    else if (what == "wide_1024_write") begin v = {128{8'ha5}}; got = uvm_hdl_deposit("tb.dut.w1024", v); v = 0; void'(uvm_hdl_read("tb.dut.w1024", v)); $display("%h", v); end
    else if (what == "wide_1025") got = uvm_hdl_read("tb.dut.w1025", v);
    else if (what == "wide_1025_write") got = uvm_hdl_deposit("tb.dut.w1025", v);
    else if (what == "wide_1025_slice") begin v = 0; got = uvm_hdl_read("tb.dut.w1025[7:0]", v); $display("%0h", v[7:0]); end
    else if (what == "wide_2048") got = uvm_hdl_read("tb.dut.w2048", v);
    else if (what == "early") got = uvm_hdl_deposit("tb.two.ptr", v);
    else if (what == "early_read") got = uvm_hdl_read("tb.two.ptr", v);
    else if (what == "early_before") got = uvm_hdl_deposit("tb.two.pp", v);
    else if (what == "full_case") got = uvm_hdl_deposit("tb.dut.sel", v);
    else if (what == "full_case_before") got = uvm_hdl_deposit("tb.dut.mode", v);
    else if (what == "force") got = uvm_hdl_force("tb.dut.r", v);
    else if (what == "force_unknown") got = uvm_hdl_force("tb.dut.nothing", v);
    else if (what == "release") got = uvm_hdl_release("tb.dut.r");
    else if (what == "release_and_read") got = uvm_hdl_release_and_read("tb.dut.r", v);
    else if (what == "edge_before_always") begin @(posedge clk); got = uvm_hdl_deposit("tb.dut.r", v); end
    else if (what == "edge_after_always") begin @(posedge clk); #0; #0; got = uvm_hdl_deposit("tb.dut.r", v); end
    else if (what == "edge_read") begin @(posedge clk); got = uvm_hdl_read("tb.dut.r", v); $display("%0h", v[7:0]); end
    else if (what == "edge_read_after") begin @(posedge clk); #0; #0; got = uvm_hdl_read("tb.dut.r", v); $display("%0h", v[7:0]); end
    else if (what == "edge_same_instant") #10;
    else if (what == "edge_later") begin @(posedge clk); #1; got = uvm_hdl_deposit("tb.dut.r", v); end
    else if (what == "edge_falling") begin @(posedge clk); @(negedge clk); got = uvm_hdl_deposit("tb.dut.r", v); end
    else if (what == "at_update") begin @(y); got = uvm_hdl_deposit("tb.dut.r", v); end
    else $fatal(1, "case %s not known", what);
    done();
    @(negedge clk); $display("%0t r %0h", $time, y ^ 8'd7);
    @(negedge clk); $display("%0t r %0h, %0d messages", $time, y ^ 8'd7, errors); $finish;
  end
endmodule
