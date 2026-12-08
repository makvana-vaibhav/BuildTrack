using Microsoft.EntityFrameworkCore;

namespace BuildTrack.API.Data;

// Same approach as Aarogyam: stored procedures return result rows that are mapped to
// keyless entities. Register each one here as a DbSet<...> and mark it keyless in
// OnModelCreating, e.g.
//   public DbSet<SiteRow> SiteRows { get; set; }
//   modelBuilder.Entity<SiteRow>().HasNoKey();
public class BuildTrackDbContext : DbContext
{
    public BuildTrackDbContext(DbContextOptions<BuildTrackDbContext> options)
        : base(options)
    {
    }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
    }
}
