namespace AVM.Business
{
    /// <summary>
    /// Geçmiş kaydı olan varlıklar silinmez, pasife alınır (soft delete).
    /// </summary>
    public enum DeleteResult
    {
        Deleted,
        Deactivated
    }
}
