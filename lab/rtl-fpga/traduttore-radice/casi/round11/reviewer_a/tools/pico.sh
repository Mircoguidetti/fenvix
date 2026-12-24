. /tmp/rev_g11_a/env.sh; S=/home/claude/strumenti/src-picorv32; mkdir -p h/pico
cat > h/pico/w1.v <<'X'
module pw_full(input clk, resetn, input mem_ready, input [31:0] mem_rdata, input [31:0] irq, output trap, mem_valid, mem_instr, output [31:0] mem_addr, mem_wdata, output [3:0] mem_wstrb, output [31:0] eoi, output trace_valid, output [35:0] trace_data);
 picorv32 #(.COMPRESSED_ISA(1), .ENABLE_MUL(1), .ENABLE_DIV(1), .ENABLE_IRQ(1), .ENABLE_TRACE(1), .BARREL_SHIFTER(1), .TWO_CYCLE_COMPARE(1), .TWO_CYCLE_ALU(1)) c(.clk(clk), .resetn(resetn), .trap(trap), .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready), .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata), .irq(irq), .eoi(eoi), .trace_valid(trace_valid), .trace_data(trace_data), .pcpi_wr(1'b0), .pcpi_rd(0), .pcpi_wait(1'b0), .pcpi_ready(1'b0)); endmodule
X
cat > h/pico/w2.v <<'X'
module pw_fast(input clk, resetn, input mem_ready, input [31:0] mem_rdata, input [31:0] irq, output trap, mem_valid, mem_instr, output [31:0] mem_addr, mem_wdata, output [3:0] mem_wstrb, output [31:0] eoi, output la_r, la_w, output [31:0] la_a);
 picorv32 #(.ENABLE_REGS_DUALPORT(0), .TWO_STAGE_SHIFT(0), .ENABLE_FAST_MUL(1), .ENABLE_DIV(1), .ENABLE_COUNTERS64(0), .CATCH_MISALIGN(0), .LATCHED_MEM_RDATA(1), .REGS_INIT_ZERO(1), .ENABLE_IRQ(1), .ENABLE_IRQ_QREGS(0), .STACKADDR(32'h1000)) c(.clk(clk), .resetn(resetn), .trap(trap), .mem_valid(mem_valid), .mem_instr(mem_instr), .mem_ready(mem_ready), .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb), .mem_rdata(mem_rdata), .irq(irq), .eoi(eoi), .mem_la_read(la_r), .mem_la_write(la_w), .mem_la_addr(la_a), .pcpi_wr(1'b0), .pcpi_rd(0), .pcpi_wait(1'b0), .pcpi_ready(1'b0)); endmodule
X
E="env -u X FRONT_PLAIN=1"; F=repo/lab/rtl-fpga/traduttore-radice/front/check.py
case $1 in
1) $E timeout 95 python3 -I $F h/pico/w1.v,$S/picorv32.v pw_full - clk=2;;
2) timeout 95 python3 -I mine.py h/pico/w1.v,$S/picorv32.v pw_full clk=2 1500;;
3) $E timeout 95 python3 -I $F h/pico/w2.v,$S/picorv32.v pw_fast - clk=2;;
4) timeout 95 python3 -I mine.py h/pico/w2.v,$S/picorv32.v pw_fast clk=2 1500;;
5) for m in picorv32_axi picorv32_wb picorv32_pcpi_fast_mul picorv32_pcpi_div picorv32_pcpi_mul; do timeout 60 python3 -I mine.py $S/picorv32.v $m "$([ $m = picorv32_wb ] && echo wb_clk_i=2 || echo clk=2)" 800; done;;
6) timeout 90 python3 -I mine.py $S/picosoc/simpleuart.v simpleuart clk=2 2000; timeout 60 python3 -I mine.py $S/picosoc/spimemio.v spimemio clk=2 2000;timeout 60 python3 -I mine.py $S/picosoc/picosoc.v,$S/picosoc/simpleuart.v,$S/picosoc/spimemio.v,$S/picorv32.v picosoc clk=2 1000;;
esac
