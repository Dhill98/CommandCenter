
#pragma once

#include <QObject>
#include <QString>
#include <QNetworkAccessManager>

class RoverBackend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool online READ isOnline NOTIFY onlineChanged)
    
    public:
    explicit RoverBackend(QObject *parent = nullptr);
    bool isOnline() const;
    void setOnline(bool online);
    Q_INVOKABLE void connectTo(const QString &address);

    

signals:
    void onlineChanged();
    void connectionFailed();

private:
    bool m_online = false;
    QNetworkAccessManager m_network;
    void handleConnectionReply(QNetworkReply *reply);
};